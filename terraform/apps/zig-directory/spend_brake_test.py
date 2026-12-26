import importlib.util
import io
import os
import pathlib
import unittest
import urllib.error
from unittest import mock

spec = importlib.util.spec_from_file_location("spend_brake", pathlib.Path(__file__).with_name("spend_brake.py"))
brake = importlib.util.module_from_spec(spec)
spec.loader.exec_module(brake)

SIZES = {"zig-directory-web": {"vcpu": 1, "memory_gib": 0.5}, "zig-directory-merge": {"vcpu": 4, "memory_gib": 16}}
ENV = {
    "ZIG_SPEND_PROJECT": "p",
    "ZIG_SPEND_REGION": "r",
    "ZIG_SPEND_WEB_SERVICE": "zig-directory-web",
    "ZIG_SPEND_SIZES": '{"zig-directory-web": {"vcpu": 1, "memory_gib": 0.5}}',
    "ZIG_SPEND_BRAKE_USD": "18",
    "ZIG_SPEND_TOKEN": "t",
}


class SpendBrakeTest(unittest.TestCase):
    def test_prices_a_known_breakdown(self):
        estimate, breakdown = brake.price_usage(
            {"zig-directory-web": 1000.0, "zig-directory-merge": 100.0},
            {"zig-directory-web": 100000},
            SIZES,
        )

        self.assertEqual(breakdown["zig-directory-web"]["usd"], 0.0754)
        self.assertEqual(breakdown["zig-directory-merge"]["usd"], 0.019)
        self.assertEqual(estimate, 0.0944)

    def test_unknown_resource_is_priced_at_the_largest_size(self):
        _, breakdown = brake.price_usage({"zig-directory-new": 100.0}, {}, SIZES)

        self.assertFalse(breakdown["zig-directory-new"]["sized"])
        self.assertEqual(breakdown["zig-directory-new"]["usd"], 0.019)

    def test_threshold_is_inclusive(self):
        self.assertTrue(brake.over_threshold(18.0, 18.0))
        self.assertFalse(brake.over_threshold(17.9999, 18.0))

    def test_policy_drops_only_all_users_from_invoker(self):
        policy = {
            "etag": "abc",
            "bindings": [
                {"role": "roles/run.invoker", "members": ["allUsers", "serviceAccount:a@x"]},
                {"role": "roles/run.viewer", "members": ["allUsers"]},
                {"role": "roles/run.developer", "members": ["user:me@x"]},
            ],
        }

        stripped = brake.policy_without_all_users(policy)

        self.assertEqual(stripped["etag"], "abc")
        self.assertEqual(
            stripped["bindings"],
            [
                {"role": "roles/run.invoker", "members": ["serviceAccount:a@x"]},
                {"role": "roles/run.viewer", "members": ["allUsers"]},
                {"role": "roles/run.developer", "members": ["user:me@x"]},
            ],
        )

    def test_policy_without_all_users_is_unchanged(self):
        policy = {"etag": "abc", "bindings": [{"role": "roles/run.invoker", "members": ["serviceAccount:a@x"]}]}

        self.assertEqual(brake.policy_without_all_users(policy), policy)

    def test_failed_read_never_pulls(self):
        with mock.patch.dict(os.environ, ENV), \
                mock.patch.object(brake, "read_usage", side_effect=OSError("monitoring down")), \
                mock.patch.object(brake, "pull_brake") as pull:
            with self.assertRaises(OSError):
                brake.main()

        pull.assert_not_called()

    def test_main_pulls_at_threshold_and_not_below(self):
        for estimate, pulls in ((18.0, 1), (17.99, 0)):
            with mock.patch.dict(os.environ, ENV), \
                    mock.patch.object(brake, "read_usage", return_value=({}, {})), \
                    mock.patch.object(brake, "price_usage", return_value=(estimate, {})), \
                    mock.patch.object(brake, "pull_brake", return_value="pulled") as pull:
                brake.main()

            self.assertEqual(pull.call_count, pulls)

    def test_pull_sets_the_stripped_policy_with_its_etag(self):
        policy = {"etag": "abc", "bindings": [{"role": "roles/run.invoker", "members": ["allUsers"]}]}

        with mock.patch.object(brake, "request_json", side_effect=[policy, {}]) as call:
            outcome = brake.pull_brake("p", "r", "s", "t", dry_run=False)

        self.assertEqual(outcome, "pulled")
        self.assertEqual(call.call_args_list[1].args[2], "POST")
        self.assertEqual(call.call_args_list[1].args[3], {"policy": {"etag": "abc", "bindings": []}})

    def test_dry_run_and_already_pulled_never_set(self):
        allowed = {"etag": "abc", "bindings": [{"role": "roles/run.invoker", "members": ["allUsers"]}]}
        closed = {"etag": "abc", "bindings": []}

        with mock.patch.object(brake, "request_json", return_value=allowed) as call:
            self.assertEqual(brake.pull_brake("p", "r", "s", "t", dry_run=True), "dry_run")
        self.assertEqual(call.call_count, 1)

        with mock.patch.object(brake, "request_json", return_value=closed) as call:
            self.assertEqual(brake.pull_brake("p", "r", "s", "t", dry_run=False), "already_pulled")
        self.assertEqual(call.call_count, 1)

    def test_read_retries_transient_errors(self):
        unavailable = urllib.error.HTTPError("https://x", 503, "unavailable", {}, None)
        replies = [TimeoutError("timed out"), unavailable, io.BytesIO(b'{"ok": true}')]

        with mock.patch.object(brake.time, "sleep"), \
                mock.patch.object(brake.urllib.request, "urlopen", side_effect=replies) as call:
            self.assertEqual(brake.request_json("https://x", "t"), {"ok": True})

        self.assertEqual(call.call_count, 3)

    def test_read_gives_up_after_the_last_attempt(self):
        with mock.patch.object(brake.time, "sleep"), \
                mock.patch.object(brake.urllib.request, "urlopen", side_effect=TimeoutError("timed out")) as call:
            with self.assertRaises(TimeoutError):
                brake.request_json("https://x", "t")

        self.assertEqual(call.call_count, brake.READ_ATTEMPTS)

    def test_denied_reads_and_writes_are_not_retried(self):
        denied = urllib.error.HTTPError("https://x", 403, "denied", {}, None)

        for method, error in (("GET", denied), ("POST", TimeoutError("timed out"))):
            with mock.patch.object(brake.urllib.request, "urlopen", side_effect=error) as call:
                with self.assertRaises(type(error)):
                    brake.request_json("https://x", "t", method, {})

            self.assertEqual(call.call_count, 1)

    def test_threshold_is_logged_even_when_the_pull_fails(self):
        with mock.patch.dict(os.environ, ENV), \
                mock.patch.object(brake, "read_usage", return_value=({}, {})), \
                mock.patch.object(brake, "price_usage", return_value=(18.0, {})), \
                mock.patch.object(brake, "pull_brake", side_effect=OSError("run down")), \
                mock.patch.object(brake, "log") as log:
            with self.assertRaises(OSError):
                brake.main()

        self.assertEqual(log.call_args.args, ("ERROR", "zig-directory spend reached threshold"))


if __name__ == "__main__":
    unittest.main()
