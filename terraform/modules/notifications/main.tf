resource "oci_ons_notification_topic" "budget" {
  compartment_id = var.compartment_ocid
  name           = var.topic_name
  description    = "Budget guardrail alerts"
  freeform_tags  = var.freeform_tags
}

resource "oci_ons_subscription" "email" {
  compartment_id = var.compartment_ocid
  topic_id       = oci_ons_notification_topic.budget.id
  protocol       = "EMAIL"
  endpoint       = var.subscription_endpoint
  freeform_tags  = var.freeform_tags
}
