"""Budget alert notifier for OCI Functions (dependency-free).

Validates an OCI budget alert-rule trigger event, computes a severity, and
formats the message that gets published to the ONS topic. Runs offline: the
OCI SDK is intentionally not used here so unit tests need no cloud access.
"""

import json
import sys

REQUIRED_EVENT_FIELDS = ("budgetId", "alertType", "threshold", "actualAmount")
VALID_ALERT_TYPES = ("ACTUAL", "FORECAST")

SEVERITY_ORDER = ("INFO", "WARNING", "CRITICAL")


def compute_severity(alert_type, threshold, percent_used):
    """Severity from alert type and how far spend went past the threshold."""
    if alert_type not in VALID_ALERT_TYPES:
        raise ValueError("unknown alert type: %r" % (alert_type,))
    if percent_used >= 100 or threshold >= 100:
        return "CRITICAL"
    if percent_used >= threshold:
        return "WARNING" if alert_type == "ACTUAL" else "INFO"
    return "INFO"


def validate_event(event):
    """Return a normalized event dict or raise ValueError."""
    if not isinstance(event, dict):
        raise ValueError("event must be a JSON object")
    missing = [f for f in REQUIRED_EVENT_FIELDS if f not in event]
    if missing:
        raise ValueError("missing fields: %s" % ", ".join(missing))
    threshold = event["threshold"]
    actual = event["actualAmount"]
    if not isinstance(threshold, (int, float)) or isinstance(threshold, bool):
        raise ValueError("threshold must be a number")
    if not isinstance(actual, (int, float)) or isinstance(actual, bool):
        raise ValueError("actualAmount must be a number")
    if threshold <= 0 or threshold > 200:
        raise ValueError("threshold out of range")
    if actual < 0:
        raise ValueError("actualAmount cannot be negative")
    if event["alertType"] not in VALID_ALERT_TYPES:
        raise ValueError("unknown alert type: %r" % (event["alertType"],))
    return {
        "budget_id": str(event["budgetId"]),
        "alert_type": event["alertType"],
        "threshold": float(threshold),
        "actual_amount": float(actual),
        "budget_amount": float(event.get("budgetAmount", 0) or 0),
        "currency": str(event.get("currency", "")) or "UNKNOWN",
    }


def format_message(norm):
    """Human-readable notification body for a normalized event."""
    if norm["budget_amount"] > 0:
        percent_used = norm["actual_amount"] / norm["budget_amount"] * 100.0
    else:
        percent_used = 0.0
    severity = compute_severity(norm["alert_type"], norm["threshold"], percent_used)
    lines = [
        "[%s] OCI budget guardrail alert" % severity,
        "budget: %s" % norm["budget_id"],
        "rule: %s threshold %.0f%%" % (norm["alert_type"], norm["threshold"]),
        "spend: %.2f %s" % (norm["actual_amount"], norm["currency"]),
    ]
    if norm["budget_amount"] > 0:
        lines.append("usage: %.1f%% of %.2f budget" % (percent_used, norm["budget_amount"]))
    return severity, "\n".join(lines)


def handle(raw):
    """Entry point: raw JSON string/bytes -> result dict."""
    try:
        event = json.loads(raw)
    except (TypeError, ValueError):
        return {"ok": False, "error": "invalid JSON"}
    try:
        norm = validate_event(event)
    except ValueError as exc:
        return {"ok": False, "error": str(exc)}
    severity, message = format_message(norm)
    return {"ok": True, "severity": severity, "message": message}


if __name__ == "__main__":
    data = sys.stdin.read()
    print(json.dumps(handle(data), indent=2, sort_keys=True))
