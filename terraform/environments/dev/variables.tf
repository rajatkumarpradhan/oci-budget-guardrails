variable "region" {
  type        = string
  default     = "ap-mumbai-1"
  description = "OCI region for the provider."
}

variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns every resource in this stack. Pass via TF_VAR_compartment_ocid; never commit."
}

variable "budget_amount" {
  type        = number
  default     = 1000
  description = "Monthly budget amount in tenancy currency."
}

variable "alert_email" {
  type        = string
  sensitive   = true
  description = "Email endpoint for budget alerts. Sensitive; pass via environment, never commit."
}

variable "notifier_function_ocid" {
  type        = string
  description = "OCID of a pre-deployed notifier function. Pass via TF_VAR_notifier_function_ocid; never commit."
}
