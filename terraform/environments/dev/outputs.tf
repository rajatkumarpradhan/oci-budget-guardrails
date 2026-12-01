output "topic_id" {
  value       = module.notifications.topic_id
  description = "Budget alert topic OCID."
}

output "budget_id" {
  value       = module.budget.budget_id
  description = "Budget OCID."
}

output "events_rule_id" {
  value       = module.events.rule_id
  description = "Events rule OCID."
}
