variable "compartment_ocid" {
  type        = string
  description = "Compartment the budget tracks (spend is measured here)."
}

variable "target_compartment_ocid" {
  type        = string
  description = "Compartment whose spend the budget watches."
}

variable "amount" {
  type        = number
  description = "Monthly budget amount in the tenancy currency."

  validation {
    condition     = var.amount > 0
    error_message = "amount must be positive."
  }
}

variable "actual_threshold_percent" {
  type        = number
  default     = 80
  description = "Alert when actual spend reaches this percent of the budget."

  validation {
    condition     = var.actual_threshold_percent > 0 && var.actual_threshold_percent <= 100
    error_message = "actual_threshold_percent must be in (0, 100]."
  }
}

variable "forecast_threshold_percent" {
  type        = number
  default     = 100
  description = "Alert when forecast spend reaches this percent of the budget."

  validation {
    condition     = var.forecast_threshold_percent > 0 && var.forecast_threshold_percent <= 200
    error_message = "forecast_threshold_percent must be in (0, 200]."
  }
}

variable "alert_recipients_topic_id" {
  type        = string
  description = "ONS topic OCID that alert rules notify."
}

variable "display_name" {
  type        = string
  default     = "monthly-guardrail"
  description = "Budget display name."
}
