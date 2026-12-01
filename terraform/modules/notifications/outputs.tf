output "topic_id" {
  value       = oci_ons_notification_topic.budget.id
  description = "OCID of the budget alert topic."
}

output "subscription_id" {
  value       = oci_ons_subscription.email.id
  description = "OCID of the email subscription."
}

output "topic_state" {
  value       = oci_ons_notification_topic.budget.state
  description = "Lifecycle state of the topic."
}

output "test_surface" {
  value = {
    topic_name          = oci_ons_notification_topic.budget.name
    protocol            = oci_ons_subscription.email.protocol
    endpoint            = oci_ons_subscription.email.endpoint
    topic_freeform_tag  = oci_ons_notification_topic.budget.freeform_tags
    subscription_target = oci_ons_subscription.email.topic_id
    topic_id            = oci_ons_notification_topic.budget.id
  }
  description = "Literal settings exposed for offline architecture tests."
  sensitive   = true
}
