import datetime
import json
import os
import time
import urllib.error
import urllib.parse
import urllib.request

METADATA_TOKEN_URL = "http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/token"
MONITORING_URL = "https://monitoring.googleapis.com/v3/projects/{project}/timeSeries"
RUN_URL = "https://run.googleapis.com/v2/projects/{project}/locations/{region}/services/{service}"
PREFIX = "zig-directory-"
READ_ATTEMPTS = 3
RETRY_DELAY_SECONDS = 2

# europe-west2 is Tier 2; Cloud Billing catalog SKUs "Services CPU/Memory Tier 2 (Request-based billing)" and "Requests".
# Request-based is the dearest billing mode, so charging every second at it errs high. No free tier is deducted.
USD_PER_VCPU_SECOND = 0.0000336
USD_PER_GIB_SECOND = 0.0000035
USD_PER_REQUEST = 0.40 / 1_000_000

SECONDS_FILTER = (
    'metric.type="run.googleapis.com/container/billable_instance_time" AND resource.type="{type}" '
    'AND resource.labels.{label} = starts_with("' + PREFIX + '")'
)
REQUESTS_FILTER = (
    'metric.type="run.googleapis.com/request_count" AND resource.type="cloud_run_revision" '
    'AND resource.labels.service_name = starts_with("' + PREFIX + '")'
)


def log(severity, message, **fields):
    print(json.dumps({"severity": severity, "message": message, **fields}), flush=True)


def is_transient(error):
    if isinstance(error, urllib.error.HTTPError):
        return error.code == 429 or error.code >= 500

    return isinstance(error, OSError)


def send(request):
    attempts = READ_ATTEMPTS if request.get_method() == "GET" else 1

    for attempt in range(1, attempts + 1):
        try:
            with urllib.request.urlopen(request, timeout=30) as response:
                return json.load(response)
        except Exception as error:
            if attempt == attempts or not is_transient(error):
                raise

            log("WARNING", f"zig-directory spend brake retrying a read: {error!r}", attempt=attempt)
            time.sleep(RETRY_DELAY_SECONDS * attempt)


def request_json(url, token, method="GET", body=None):
    data = None if body is None else json.dumps(body).encode()
    headers = {"Authorization": f"Bearer {token}", "Content-Type": "application/json"}

    return send(urllib.request.Request(url, data=data, headers=headers, method=method))


def access_token():
    if os.environ.get("ZIG_SPEND_TOKEN"):
        return os.environ["ZIG_SPEND_TOKEN"]

    return send(urllib.request.Request(METADATA_TOKEN_URL, headers={"Metadata-Flavor": "Google"}))["access_token"]


def month_start(now):
    return now.replace(day=1, hour=0, minute=0, second=0, microsecond=0)


def iso(moment):
    return moment.strftime("%Y-%m-%dT%H:%M:%SZ")


def read_totals(project, token, now, flt, label, field):
    totals = {}
    page = ""

    while True:
        params = {
            "filter": flt,
            "interval.startTime": iso(month_start(now)),
            "interval.endTime": iso(now),
            "aggregation.alignmentPeriod": "86400s",
            "aggregation.perSeriesAligner": "ALIGN_SUM",
            "pageSize": "1000",
        }
        if page:
            params["pageToken"] = page

        url = MONITORING_URL.format(project=project) + "?" + urllib.parse.urlencode(params)
        reply = request_json(url, token)

        for series in reply.get("timeSeries", []):
            name = series["resource"]["labels"][label]
            total = sum(float(point["value"].get(field, 0)) for point in series["points"])
            totals[name] = totals.get(name, 0.0) + total

        page = reply.get("nextPageToken", "")
        if not page:
            return totals


def read_usage(project, token, now):
    seconds = {}
    resources = (("cloud_run_revision", "service_name"), ("cloud_run_job", "job_name"))

    for resource_type, label in resources:
        flt = SECONDS_FILTER.format(type=resource_type, label=label)
        for name, total in read_totals(project, token, now, flt, label, "doubleValue").items():
            seconds[name] = seconds.get(name, 0.0) + total

    return seconds, read_totals(project, token, now, REQUESTS_FILTER, "service_name", "int64Value")


def price_usage(seconds, requests, sizes):
    # A resource missing from the sizes is priced at the largest known size, so a new service cannot go unmetered.
    largest = {
        "vcpu": max(size["vcpu"] for size in sizes.values()),
        "memory_gib": max(size["memory_gib"] for size in sizes.values()),
    }
    breakdown = {}

    for name in sorted(set(seconds) | set(requests)):
        size = sizes.get(name, largest)
        resource_seconds = seconds.get(name, 0.0)
        resource_requests = requests.get(name, 0.0)
        usd = (
            resource_seconds * (size["vcpu"] * USD_PER_VCPU_SECOND + size["memory_gib"] * USD_PER_GIB_SECOND)
            + resource_requests * USD_PER_REQUEST
        )
        breakdown[name] = {
            "seconds": round(resource_seconds, 1),
            "requests": int(resource_requests),
            "sized": name in sizes,
            "usd": round(usd, 4),
        }

    return round(sum(item["usd"] for item in breakdown.values()), 4), breakdown


def over_threshold(estimate_usd, threshold_usd):
    return estimate_usd >= threshold_usd


def policy_without_all_users(policy):
    bindings = []

    for binding in policy.get("bindings", []):
        if binding["role"] == "roles/run.invoker":
            binding = {**binding, "members": [member for member in binding["members"] if member != "allUsers"]}
        if binding["members"]:
            bindings.append(binding)

    return {**policy, "bindings": bindings}


def pull_brake(project, region, service, token, dry_run):
    url = RUN_URL.format(project=project, region=region, service=service)
    policy = request_json(url + ":getIamPolicy", token)
    stripped = policy_without_all_users(policy)

    if stripped == policy:
        return "already_pulled"
    if dry_run:
        return "dry_run"

    request_json(url + ":setIamPolicy", token, "POST", {"policy": stripped})
    return "pulled"


def main():
    project = os.environ["ZIG_SPEND_PROJECT"]
    region = os.environ["ZIG_SPEND_REGION"]
    service = os.environ["ZIG_SPEND_WEB_SERVICE"]
    sizes = json.loads(os.environ["ZIG_SPEND_SIZES"])
    threshold = float(os.environ["ZIG_SPEND_BRAKE_USD"])
    dry_run = os.environ.get("ZIG_SPEND_DRY_RUN") == "1"
    now = datetime.datetime.now(datetime.timezone.utc)
    token = access_token()

    seconds, requests = read_usage(project, token, now)
    estimate, breakdown = price_usage(seconds, requests, sizes)
    fields = {"estimate_usd": estimate, "threshold_usd": threshold, "since": iso(month_start(now)), "breakdown": breakdown}

    if not over_threshold(estimate, threshold):
        log("INFO", "zig-directory spend below threshold", **fields)
        return

    log("ERROR", "zig-directory spend reached threshold", **fields)
    outcome = pull_brake(project, region, service, token, dry_run)
    log("ERROR", "zig-directory spend brake pulled", outcome=outcome, dry_run=dry_run, **fields)


if __name__ == "__main__":
    try:
        main()
    except Exception as error:
        log("ERROR", f"zig-directory spend brake failed: {error!r}")
        raise
