variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns the notification topic."
}

variable "topic_name" {
  type        = string
  description = "Name of the ONS topic for budget alerts."

  validation {
    condition     = length(var.topic_name) > 0 && length(var.topic_name) <= 255
    error_message = "topic_name must be 1-255 characters."
  }
}

variable "subscription_endpoint" {
  type        = string
  sensitive   = true
  description = "Email endpoint for the budget alert subscription. Sensitive; pass via environment, never commit."

  validation {
    condition     = can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.subscription_endpoint))
    error_message = "subscription_endpoint must look like an email address."
  }
}

variable "freeform_tags" {
  type        = map(string)
  default     = {}
  description = "Freeform tags applied to created resources."
}
