output "budget_id" {
  value       = oci_budget_budget.monthly.id
  description = "OCID of the budget."
}

output "actual_alert_rule_id" {
  value       = oci_budget_alert_rule.actual.id
  description = "OCID of the actual-spend alert rule."
}

output "forecast_alert_rule_id" {
  value       = oci_budget_alert_rule.forecast.id
  description = "OCID of the forecast-spend alert rule."
}

output "test_surface" {
  value = {
    amount              = oci_budget_budget.monthly.amount
    reset_period        = oci_budget_budget.monthly.reset_period
    actual_threshold    = oci_budget_alert_rule.actual.threshold
    actual_type         = oci_budget_alert_rule.actual.type
    forecast_threshold  = oci_budget_alert_rule.forecast.threshold
    forecast_type       = oci_budget_alert_rule.forecast.type
    threshold_type      = oci_budget_alert_rule.actual.threshold_type
    actual_recipients   = oci_budget_alert_rule.actual.recipients
    forecast_recipients = oci_budget_alert_rule.forecast.recipients
    alert_rule_count    = 2
  }
  description = "Literal settings exposed for offline architecture tests."
}
