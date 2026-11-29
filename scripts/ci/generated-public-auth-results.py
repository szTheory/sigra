#!/usr/bin/env python3
"""Validate and sanitize a generated public-auth Playwright JUnit report."""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import subprocess
import sys
import tempfile
import time
import xml.etree.ElementTree as ET
from pathlib import Path


SCENARIOS = {
    "confirmation_code": ("@confirmation", "the delivered code remains correctable"),
    "registration": ("@registration", "first-time visitor recovers from a rejected submission"),
    "reset_request": ("@reset", "visitor recovers from invalid email"),
    "password_change": ("@password-change", "visitor corrects the delivered reset form"),
    "settings_email": ("@settings-email", "signed-in user confirms a pending email change"),
    "settings_password": (
        "@settings-password",
        "signed-in user proves current-password change and session boundaries",
    ),
    "settings_sessions": (
        "@settings-sessions",
        "signed-in user revokes only the selected session",
    ),
    "settings_deletion": (
        "@settings-deletion",
        "passwordless user confirms deletion and keeps the recovery path",
    ),
    "passwordless_step_up": (
        "@passwordless-step-up",
        "passwordless user proves the account and current session by email",
    ),
    "first_password": (
        "@first-password",
        "eligible passwordless user sets a first password after fresh proof",
    ),
    "settings_mfa": (
        "@settings-mfa",
        "signed-in user enrolls MFA and recovers with a one-time backup code",
    ),
    "settings_passkeys": (
        "@settings-passkeys",
        "signed-in user registers and removes a passkey",
    ),
    "controller_mfa": (
        "@controller-mfa",
        "controller host completes an MFA challenge",
    ),
    "reactivation_keep": ("@reactivation", "returning account can keep its account"),
    "reactivation_signout": ("@reactivation", "keyboard sign-out ends the session"),
    "reactivation_active": ("@reactivation", "active account recovery and deletion revoke"),
    "invitation_signup": ("@invitation", "visitor copies the delivered address"),
    "invitation_existing_account_switch": (
        "@invitation",
        "existing account switches from a mismatched session",
    ),
    "invitation_already_accepted": (
        "@invitation",
        "independently accepted delivery renders terminal sign-in recovery",
    ),
    "invitation_invalid": ("@invitation", "invalid link offers a new invitation"),
    "invitation_expired": ("@invitation", "expired link offers an accurate resend recovery"),
    "invitation_revoked": ("@invitation", "revoked link offers accurate recovery"),
    "organizations_disabled": (
        "@no-organizations",
        "disabled host returns an uncached 404",
    ),
}

FINGERPRINT_PATHS = (
    "priv/templates/sigra.install/organizations/live/invitation_accept_live.ex",
    "priv/templates/sigra.install/organizations/organizations.ex",
    "priv/templates/sigra.install/organizations/organization_invitation_email.ex",
    "priv/templates/sigra.install/core/settings_live.ex",
    "priv/templates/sigra.install/core/mfa_settings_live.ex",
    "priv/templates/sigra.install/core/mfa_challenge_live.ex",
    "priv/templates/sigra.install/core/mfa_challenge_html.ex",
    "priv/templates/sigra.install/core/session_live.ex",
    "priv/templates/sigra.install/core/session_controller.ex",
    "priv/templates/sigra.install/passkeys/router_injection.ex",
    "priv/templates/sigra.install/core/sudo_controller.ex",
    "priv/templates/sigra.install/core/sudo_html.ex",
    "priv/templates/sigra.install/core/emails.ex",
    "lib/sigra/workers/email_delivery.ex",
    "priv/templates/sigra.install/core/auth.ex",
    "lib/sigra/install/features/core.ex",
    "lib/sigra/install/features/passkeys.ex",
    "priv/templates/sigra.install/passkeys/create_user_passkeys.exs",
    "priv/templates/sigra.install/passkeys/passkey_hooks.js",
    "priv/templates/sigra.install/passkeys/user_passkey.ex",
    "scripts/ci/generated-public-auth-results.py",
    "scripts/ci/test-generated-public-auth-results.py",
    "test/example/priv/playwright/spec-ownership.json",
    ".github/workflows/ci.yml",
    "priv/templates/sigra.install/core/mfa_challenge_controller.ex",
    "priv/templates/sigra.install/core/user_auth.ex",
    "priv/templates/sigra.install/admin/router_injection.ex",
    "lib/sigra/install/features/admin.ex",
    "lib/sigra/live_view/admin_scope.ex",
    "priv/templates/sigra.install/core/create_audit_events.exs",
    "scripts/ci/generated-public-auth-invitations.exs",
    "scripts/ci/generated-public-auth-recovery.exs",
    "scripts/ci/generated-public-auth-smoke.sh",
    "test/example/priv/playwright/tests/generated-public-auth.spec.ts",
)


def selected_scenarios(core: str, passkeys: str, organizations: str, journey: str) -> list[str]:
    if journey == "no-organizations":
        return ["organizations_disabled"]
    if journey == "invitation":
        return [
            "invitation_signup",
            "invitation_existing_account_switch",
            "invitation_already_accepted",
            "invitation_invalid",
            "invitation_expired",
            "invitation_revoked",
        ]
    if journey:
        matches = [key for key, (tag, _) in SCENARIOS.items() if tag == f"@{journey}"]
        if journey == "reactivation" and core != "live":
            return []
        if journey in {
            "settings-email",
            "settings-password",
            "settings-sessions",
            "settings-deletion",
            "passwordless-step-up",
            "first-password",
        } and core != "live":
            return []
        if journey == "settings-mfa" and (core != "live" or passkeys != "off"):
            return []
        if journey == "settings-passkeys" and (core != "live" or passkeys != "on"):
            return []
        if journey == "controller-mfa" and (core != "controller" or passkeys != "off"):
            return []
        return matches

    if organizations != "on":
        return ["organizations_disabled"]

    selected = [
        "confirmation_code",
        "registration",
        "reset_request",
        "password_change",
        "invitation_signup",
        "invitation_existing_account_switch",
        "invitation_already_accepted",
        "invitation_invalid",
        "invitation_expired",
        "invitation_revoked",
    ]
    if core == "live":
        selected.extend(
            [
                "reactivation_keep",
                "reactivation_signout",
                "reactivation_active",
                "passwordless_step_up",
                "first_password",
                "settings_email",
                "settings_password",
                "settings_sessions",
                "settings_deletion",
            ]
        )
        selected.append("settings_passkeys" if passkeys == "on" else "settings_mfa")
    elif passkeys == "off":
        selected.append("controller_mfa")
    return selected


def fingerprint(root: Path) -> str:
    digest = hashlib.sha256()
    for relative in FINGERPRINT_PATHS:
        path = root / relative
        if not path.is_file():
            continue
        digest.update(relative.encode())
        digest.update(b"\0")
        digest.update(path.read_bytes())
        digest.update(b"\0")
    return digest.hexdigest()


def repository_revision(root: Path) -> str:
    try:
        return subprocess.check_output(
            ["git", "rev-parse", "HEAD"], cwd=root, text=True, stderr=subprocess.DEVNULL
        ).strip()
    except (OSError, subprocess.CalledProcessError):
        return "unknown"


def tree_is_dirty(root: Path) -> bool:
    try:
        result = subprocess.run(
            ["git", "status", "--porcelain=v1", "--untracked-files=all"],
            cwd=root,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL,
            check=False,
        )
        return result.returncode != 0 or bool(result.stdout.strip())
    except OSError:
        return True


def read_cases(path: Path) -> list[dict[str, object]]:
    root = ET.parse(path).getroot()
    cases = []
    for node in root.iter("testcase"):
        title = node.attrib.get("name", "")
        outcome_nodes = [node.find("failure"), node.find("error")]
        failures = [failure for failure in outcome_nodes if failure is not None]
        failure_detail = " ".join(
            str(failure.attrib.get("message", "")) + " " + str(failure.text or "")
            for failure in failures
        )
        case = {
            "title": title,
            "duration_seconds": max(0.0, float(node.attrib.get("time", "0") or 0)),
            "skipped": node.find("skipped") is not None,
            "failed": bool(failures),
            "failure_summary": sanitize_failure(failure_detail),
            "failure_location": safe_failure_location(failure_detail),
        }
        cases.append(case)
    return cases


def sanitize_failure(value: str) -> str:
    value = value.splitlines()[0] if value else ""
    value = re.sub(r"https?://[^\s\"'<>]+", "[url]", value)
    value = re.sub(r"/invitations/[^/?\s]+", "/invitations/[token]", value)
    value = re.sub(r"/users/sudo/confirm/[^/?\s]+", "/users/sudo/confirm/[token]", value)
    value = re.sub(r"/users/log_in/[^/?\s]+", "/users/log_in/[token]", value)
    value = re.sub(r"[\w.+-]+@[\w.-]+\.[A-Za-z]{2,}", "[email]", value)
    value = re.sub(r"CorrectHorseBatteryStaple123!", "[password]", value)
    value = re.sub(r"\b[0-9a-fA-F]{8}-[0-9a-fA-F-]{27,}\b", "[id]", value)
    value = re.sub(r"\b[A-Za-z0-9_-]{16,}\b", "[credential]", value)
    value = re.sub(
        r"(?i)\b(authorization|cookie|password|token)(\s*[:=]\s*)[^\s,;]+",
        r"\1\2[redacted]",
        value,
    )
    return " ".join(value.split())[:300]


def safe_failure_location(value: str) -> dict[str, int | str] | None:
    """Expose only the fixed browser spec path and numeric source coordinates."""
    match = re.search(
        r"(?:^|[/\\])generated-public-auth\.spec\.ts:(\d+):(\d+)", value
    )
    if not match:
        return None
    return {
        "file": "tests/generated-public-auth.spec.ts",
        "line": int(match.group(1)),
        "column": int(match.group(2)),
    }


def write_output(path: Path, payload: dict[str, object]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(
        mode="w", encoding="utf-8", dir=path.parent, prefix=f".{path.name}.", delete=False
    ) as handle:
        temporary = Path(handle.name)
        json.dump(payload, handle, indent=2, sort_keys=True)
        handle.write("\n")
    temporary.replace(path)


def validate_cases(
    cases: list[dict[str, object]], expected: list[str]
) -> tuple[list[str], dict[str, dict[str, object]]]:
    """Validate one JUnit report against the selected composition's scenarios."""
    reasons: list[str] = []
    observed: dict[str, dict[str, object]] = {}
    matched_indexes: set[int] = set()

    for key in expected:
        _, title_fragment = SCENARIOS[key]
        matches = [
            (index, case)
            for index, case in enumerate(cases)
            if title_fragment in str(case["title"])
        ]
        matched_indexes.update(index for index, _ in matches)
        if not matches:
            reasons.append(f"missing_{key}")
            continue
        if len(matches) != 1:
            reasons.append(f"duplicate_{key}")
            continue
        case = matches[0][1]
        if case["skipped"]:
            reasons.append(f"skipped_{key}")
        if case["failed"]:
            reasons.append(f"failed_{key}")
        observed[key] = {
            "status": "fail" if case["skipped"] or case["failed"] else "pass",
            "duration_seconds": round(float(case["duration_seconds"]), 3),
            **(
                {"failure_summary": case["failure_summary"]}
                if case["failed"] and case["failure_summary"]
                else {}
            ),
            **(
                {"failure_location": case["failure_location"]}
                if case["failed"] and case["failure_location"]
                else {}
            ),
        }

    for index, case in enumerate(cases):
        if index not in matched_indexes:
            reasons.append("unexpected_case")
            if case["skipped"]:
                reasons.append("unexpected_skipped_case")
            if case["failed"]:
                reasons.append("unexpected_failed_case")

    return list(dict.fromkeys(reasons)), observed


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--junit", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--source-root", required=True, type=Path)
    parser.add_argument("--core", required=True, choices=["live", "controller"])
    parser.add_argument("--passkeys", required=True, choices=["on", "off"])
    parser.add_argument("--organizations", required=True, choices=["on", "off"])
    parser.add_argument("--journey", default="")
    parser.add_argument("--runner-mode", choices=["matrix", "scoped"], default="scoped")
    parser.add_argument(
        "--spec",
        default="tests/generated-public-auth.spec.ts",
        choices=["tests/generated-public-auth.spec.ts"],
    )
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--timing", action="append", default=[])
    args = parser.parse_args()

    started = time.monotonic()
    reasons: list[str] = []
    cases: list[dict[str, object]] = []
    junit = args.junit
    if not junit.is_file() or junit.stat().st_size == 0:
        reasons.append("missing_or_empty_report")
    else:
        try:
            cases = read_cases(junit)
        except (ET.ParseError, OSError, ValueError):
            reasons.append("invalid_report")
    if not cases and "missing_or_empty_report" not in reasons and "invalid_report" not in reasons:
        reasons.append("zero_selected_cases")

    expected = selected_scenarios(args.core, args.passkeys, args.organizations, args.journey)
    if not expected:
        reasons.append("no_required_scenarios_for_composition")
    stage_timings: dict[str, float] = {}
    for item in args.timing:
        name, separator, value = item.partition("=")
        if separator and name and name.endswith("_seconds"):
            try:
                stage_timings[name] = max(0.0, round(float(value), 3))
            except ValueError:
                reasons.append("invalid_timing")
        else:
            reasons.append("invalid_timing")
    case_reasons, observed = validate_cases(cases, expected)
    reasons.extend(case_reasons)
    reasons = list(dict.fromkeys(reasons))
    payload = {
        "schema_version": 1,
        "evidence_type": "generated_host_browser",
        "source": {
            "revision": repository_revision(args.source_root),
            "working_tree": "dirty" if tree_is_dirty(args.source_root) else "clean",
            "fingerprint_sha256": fingerprint(args.source_root),
            "fingerprint_scope": list(FINGERPRINT_PATHS),
        },
        "configuration": {
            "core": args.core,
            "passkeys": args.passkeys,
            "organizations": args.organizations,
            "journey": args.journey or "all-applicable",
        },
        "runner_invocation": {
            "runner": "scripts/ci/generated-public-auth-smoke.sh",
            "mode": args.runner_mode,
            "spec": args.spec,
            "core": args.core,
            "passkeys": args.passkeys,
            "organizations": args.organizations,
            "journey": args.journey or "all-applicable",
        },
        "fixture": {
            "kind": "fresh_generated_host",
            "run_id": args.run_id,
            "identity": "Disposable generated Phoenix host with run-unique synthetic accounts; credentials and token payloads excluded.",
            "cleanup": "The runner removes the host, run-owned database, raw JUnit, browser attachments, and temporary workdir; only the sanitized receipt is written to the caller-selected results directory.",
        },
        "result": {
            "status": "pass" if not reasons else "fail",
            "tests": len(cases),
            "passed_cases": sum(
                1 for case in cases if not case["failed"] and not case["skipped"]
            ),
            "failed_cases": sum(1 for case in cases if case["failed"]),
            "skipped_cases": sum(1 for case in cases if case["skipped"]),
            "scenarios": [
                {"name": key, **observed[key]}
                for key in expected
                if key in observed
            ],
            "gate_reasons": reasons,
        },
        "report": {
            "format": "junit",
            "duration_seconds": round(
                sum(float(case["duration_seconds"]) for case in cases), 3
            ),
            "stage_timings_seconds": stage_timings,
        },
        "gate_duration_seconds": round(time.monotonic() - started, 3),
    }
    write_output(args.output, payload)
    if reasons:
        print("FAIL generated public-auth result gate: " + ", ".join(reasons), file=sys.stderr)
        for key in expected:
            scenario = observed.get(key)
            if scenario and scenario.get("failure_summary"):
                print(
                    f"  {key}: {scenario['failure_summary']}",
                    file=sys.stderr,
                )
                location = scenario.get("failure_location")
                if location:
                    print(
                        f"    at {location['file']}:{location['line']}:{location['column']}",
                        file=sys.stderr,
                    )
        return 1
    print(
        f"PASS generated public-auth result gate: {len(observed)} required scenarios; "
        f"sanitized={args.output}"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
