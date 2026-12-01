output "rule_id" {
  value       = oci_events_rule.budget_alert.id
  description = "OCID of the events rule."
}

output "rule_state" {
  value       = oci_events_rule.budget_alert.state
  description = "Lifecycle state of the rule."
}

output "test_surface" {
  value = {
    enabled         = oci_events_rule.budget_alert.is_enabled
    condition       = oci_events_rule.budget_alert.condition
    action_type     = one([for a in oci_events_rule.budget_alert.actions : one([for inner in a.actions : inner.action_type])])
    function_target = one([for a in oci_events_rule.budget_alert.actions : one([for inner in a.actions : inner.function_id])])
  }
  description = "Literal settings exposed for offline architecture tests."
}
