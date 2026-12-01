resource "oci_budget_budget" "monthly" {
  compartment_id                        = var.compartment_ocid
  amount                                = var.amount
  reset_period                          = "MONTHLY"
  targets                               = [var.target_compartment_ocid]
  display_name                          = var.display_name
  description                           = "Monthly spend guardrail with actual and forecast alerts"
  budget_processing_period_start_offset = 10
}

resource "oci_budget_alert_rule" "actual" {
  budget_id      = oci_budget_budget.monthly.id
  threshold      = var.actual_threshold_percent
  threshold_type = "PERCENTAGE"
  type           = "ACTUAL"
  display_name   = "actual-spend-${var.actual_threshold_percent}pct"
  description    = "Actual spend crossed the configured percent of the monthly budget"
  recipients     = var.alert_recipients_topic_id
  message        = "Actual spend reached ${var.actual_threshold_percent}% of the monthly guardrail budget."
}

resource "oci_budget_alert_rule" "forecast" {
  budget_id      = oci_budget_budget.monthly.id
  threshold      = var.forecast_threshold_percent
  threshold_type = "PERCENTAGE"
  type           = "FORECAST"
  display_name   = "forecast-spend-${var.forecast_threshold_percent}pct"
  description    = "Forecast spend crossed the configured percent of the monthly budget"
  recipients     = var.alert_recipients_topic_id
  message        = "Forecast spend reached ${var.forecast_threshold_percent}% of the monthly guardrail budget."
}
