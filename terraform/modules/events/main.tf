resource "oci_events_rule" "budget_alert" {
  compartment_id = var.compartment_ocid
  display_name   = var.display_name
  description    = "Route budget alert-rule triggers to the notifier function"
  is_enabled     = var.is_enabled

  condition = jsonencode({
    eventType = [var.budget_event_type]
  })

  actions {
    actions {
      action_type = "FAAS"
      is_enabled  = true
      function_id = var.function_id
    }
  }
}
