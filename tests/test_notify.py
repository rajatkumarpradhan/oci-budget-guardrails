import json
import unittest

from fn.notify.handler import (
    compute_severity,
    format_message,
    handle,
    validate_event,
)

GOOD = {
    "budgetId": "ocid1.budget.oc1..abc",
    "alertType": "ACTUAL",
    "threshold": 80,
    "actualAmount": 850.0,
    "budgetAmount": 1000.0,
    "currency": "INR",
}


class TestValidate(unittest.TestCase):
    def test_good_event_normalizes(self):
        norm = validate_event(dict(GOOD))
        self.assertEqual(norm["alert_type"], "ACTUAL")
        self.assertEqual(norm["threshold"], 80.0)
        self.assertEqual(norm["currency"], "INR")

    def test_missing_field_rejected(self):
        bad = dict(GOOD)
        del bad["threshold"]
        with self.assertRaises(ValueError):
            validate_event(bad)

    def test_non_dict_rejected(self):
        with self.assertRaises(ValueError):
            validate_event(["not", "a", "dict"])

    def test_bool_threshold_rejected(self):
        bad = dict(GOOD, threshold=True)
        with self.assertRaises(ValueError):
            validate_event(bad)

    def test_negative_amount_rejected(self):
        with self.assertRaises(ValueError):
            validate_event(dict(GOOD, actualAmount=-5))

    def test_threshold_range(self):
        with self.assertRaises(ValueError):
            validate_event(dict(GOOD, threshold=0))
        with self.assertRaises(ValueError):
            validate_event(dict(GOOD, threshold=250))

    def test_unknown_alert_type_rejected(self):
        with self.assertRaises(ValueError):
            validate_event(dict(GOOD, alertType="PREDICTED"))

    def test_default_currency_unknown(self):
        ev = dict(GOOD)
        del ev["currency"]
        self.assertEqual(validate_event(ev)["currency"], "UNKNOWN")


class TestSeverity(unittest.TestCase):
    def test_warning_at_threshold_actual(self):
        self.assertEqual(compute_severity("ACTUAL", 80, 85.0), "WARNING")

    def test_info_below_threshold(self):
        self.assertEqual(compute_severity("ACTUAL", 80, 10.0), "INFO")

    def test_critical_at_100(self):
        self.assertEqual(compute_severity("ACTUAL", 80, 100.0), "CRITICAL")
        self.assertEqual(compute_severity("FORECAST", 100, 50.0), "CRITICAL")

    def test_forecast_warning_is_info(self):
        self.assertEqual(compute_severity("FORECAST", 90, 95.0), "INFO")

    def test_bad_type_raises(self):
        with self.assertRaises(ValueError):
            compute_severity("PREDICTED", 80, 90.0)


class TestFormatAndHandle(unittest.TestCase):
    def test_message_contains_key_facts(self):
        norm = validate_event(dict(GOOD))
        severity, msg = format_message(norm)
        self.assertEqual(severity, "WARNING")
        self.assertIn("85.0% of 1000.00 budget", msg)
        self.assertIn("850.00 INR", msg)

    def test_handle_good(self):
        out = handle(json.dumps(GOOD))
        self.assertTrue(out["ok"])
        self.assertEqual(out["severity"], "WARNING")

    def test_handle_invalid_json(self):
        self.assertFalse(handle("{not json")["ok"])

    def test_handle_invalid_event(self):
        out = handle(json.dumps({"budgetId": "x"}))
        self.assertFalse(out["ok"])
        self.assertIn("missing fields", out["error"])

    def test_no_budget_amount_omits_usage_line(self):
        ev = dict(GOOD)
        del ev["budgetAmount"]
        norm = validate_event(ev)
        _, msg = format_message(norm)
        self.assertNotIn("usage:", msg)


if __name__ == "__main__":
    unittest.main()
