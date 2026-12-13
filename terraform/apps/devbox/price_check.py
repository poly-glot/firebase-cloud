import json
import os
import urllib.request

METADATA_TOKEN_URL = "http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/token"
SKU_PRICE_URL = "https://cloudbilling.googleapis.com/v1beta/skus/{sku}/price?currencyCode=USD"
HOURS_PER_MONTH = 730


def log(severity, message, **fields):
    print(json.dumps({"severity": severity, "message": message, **fields}), flush=True)


def fetch_json(url, headers):
    with urllib.request.urlopen(urllib.request.Request(url, headers=headers), timeout=30) as response:
        return json.load(response)


def access_token():
    return fetch_json(METADATA_TOKEN_URL, {"Metadata-Flavor": "Google"})["access_token"]


def unit_price(sku, token):
    price = fetch_json(SKU_PRICE_URL.format(sku=sku), {"Authorization": f"Bearer {token}"})
    list_price = price["rate"]["tiers"][-1]["listPrice"]
    return int(list_price.get("units", 0)) + list_price.get("nanos", 0) / 1e9


def check_site(zone, site, token, tolerance):
    hourly = site["vcpus"] * unit_price(site["core_sku"], token) + site["memory_gib"] * unit_price(site["ram_sku"], token)
    limit = site["expected_hourly_usd"] * tolerance
    fields = {
        "zone": zone,
        "machine_type": site["machine_type"],
        "hourly_usd": round(hourly, 6),
        "monthly_usd": round(hourly * HOURS_PER_MONTH, 2),
        "expected_monthly_usd": round(site["expected_hourly_usd"] * HOURS_PER_MONTH, 2),
    }

    if hourly > limit:
        log("ERROR", f"devbox spot price above expected in {zone}", **fields)
        return

    log("INFO", f"devbox spot price as expected in {zone}", **fields)


def main():
    sites = json.loads(os.environ["DEVBOX_SITES"])
    tolerance = float(os.environ["DEVBOX_PRICE_TOLERANCE"])
    token = access_token()

    for zone, site in sites.items():
        check_site(zone, site, token, tolerance)


try:
    main()
except Exception as error:
    log("ERROR", f"devbox price check failed: {error!r}")
    raise
