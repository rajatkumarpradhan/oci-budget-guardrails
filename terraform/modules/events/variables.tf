variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns the events rule."
}

variable "display_name" {
  type        = string
  default     = "budget-alert-to-notifier"
  description = "Events rule display name."
}

variable "budget_event_type" {
  type        = string
  default     = "com.oraclecloud.budgets.createalertruletrigger"
  description = "Event type emitted when a budget alert rule triggers."
}

variable "function_id" {
  type        = string
  description = "OCID of the notifier function invoked by the rule."
}

variable "is_enabled" {
  type        = bool
  default     = true
  description = "Whether the rule is enabled."
}
