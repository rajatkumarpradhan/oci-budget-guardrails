module "notifications" {
  source = "../../modules/notifications"

  compartment_ocid      = var.compartment_ocid
  topic_name            = "budget-guardrail-alerts"
  subscription_endpoint = var.alert_email
  freeform_tags = {
    project = "oci-budget-guardrails"
    track   = "ootb"
  }
}

module "budget" {
  source = "../../modules/budget"

  compartment_ocid          = var.compartment_ocid
  target_compartment_ocid   = var.compartment_ocid
  amount                    = var.budget_amount
  alert_recipients_topic_id = module.notifications.topic_id
}

module "events" {
  source = "../../modules/events"

  compartment_ocid = var.compartment_ocid
  function_id      = var.notifier_function_ocid
}
