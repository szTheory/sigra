#!/usr/bin/env python3
"""Fixture checks for the generated public-auth result manifest."""

from __future__ import annotations

import importlib.util
import sys
import unittest
from pathlib import Path

sys.dont_write_bytecode = True


RESULTS_PATH = Path(__file__).with_name("generated-public-auth-results.py")
SPEC = importlib.util.spec_from_file_location("generated_public_auth_results", RESULTS_PATH)
assert SPEC is not None and SPEC.loader is not None
RESULTS = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(RESULTS)


COMPOSITIONS = [
    (core, passkeys, organizations, journey)
    for core in ("live", "controller")
    for passkeys in ("off", "on")
    for organizations, journey in (("on", ""), ("off", "no-organizations"))
]


def passing_case(title: str) -> dict[str, object]:
    return {
        "title": title,
        "duration_seconds": 0.25,
        "skipped": False,
        "failed": False,
        "failure_summary": "",
        "failure_location": None,
    }


class GeneratedPublicAuthResultContractTest(unittest.TestCase):
    def test_success_and_manifest_failures_for_every_supported_composition(self) -> None:
        for core, passkeys, organizations, journey in COMPOSITIONS:
            with self.subTest(
                core=core,
                passkeys=passkeys,
                organizations=organizations,
                journey=journey or "matrix",
            ):
                expected = RESULTS.selected_scenarios(
                    core, passkeys, organizations, journey
                )
                if not journey:
                    expected_matrix_counts = {
                        ("live", "off"): 20,
                        ("live", "on"): 20,
                        ("controller", "off"): 11,
                        ("controller", "on"): 10,
                    }
                    self.assertEqual(
                        len(expected),
                        expected_matrix_counts[(core, passkeys)],
                    )

                if core == "live" and not journey and organizations == "on":
                    self.assertIn("passwordless_step_up", expected)
                    self.assertIn("first_password", expected)

                baseline = [
                    passing_case(RESULTS.SCENARIOS[key][1]) for key in expected
                ]
                reasons, observed = RESULTS.validate_cases(baseline, expected)
                self.assertEqual(reasons, [])
                self.assertEqual(set(observed), set(expected))

                missing = baseline[1:]
                reasons, _ = RESULTS.validate_cases(missing, expected)
                self.assertIn(f"missing_{expected[0]}", reasons)

                duplicated = [*baseline, dict(baseline[0])]
                reasons, _ = RESULTS.validate_cases(duplicated, expected)
                self.assertIn(f"duplicate_{expected[0]}", reasons)

                skipped = [dict(case) for case in baseline]
                skipped[0]["skipped"] = True
                reasons, _ = RESULTS.validate_cases(skipped, expected)
                self.assertIn(f"skipped_{expected[0]}", reasons)
                self.assertNotIn("unexpected_skipped_case", reasons)

                failed = [dict(case) for case in baseline]
                failed[0]["failed"] = True
                failed[0]["failure_summary"] = "safe fixture failure"
                reasons, _ = RESULTS.validate_cases(failed, expected)
                self.assertIn(f"failed_{expected[0]}", reasons)
                self.assertNotIn("unexpected_failed_case", reasons)

                unexpected = [*baseline, passing_case("unowned passing browser case")]
                reasons, _ = RESULTS.validate_cases(unexpected, expected)
                self.assertIn("unexpected_case", reasons)

                unexpected_failed = [*baseline, dict(passing_case("unowned failed browser case"))]
                unexpected_failed[-1]["failed"] = True
                unexpected_failed[-1]["failure_summary"] = "safe fixture failure"
                reasons, _ = RESULTS.validate_cases(unexpected_failed, expected)
                self.assertIn("unexpected_case", reasons)
                self.assertIn("unexpected_failed_case", reasons)

                unexpected_skipped = [*baseline, dict(passing_case("unowned skipped browser case"))]
                unexpected_skipped[-1]["skipped"] = True
                reasons, _ = RESULTS.validate_cases(unexpected_skipped, expected)
                self.assertIn("unexpected_case", reasons)
                self.assertIn("unexpected_skipped_case", reasons)


if __name__ == "__main__":
    unittest.main(verbosity=2)
