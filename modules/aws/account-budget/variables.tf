variable "budget_name" {
  description = "Name of the monthly AWS cost budget"
  type        = string
  default     = "monthly-account-cost-guardrail"
}

variable "limit_amount_usd" {
  description = "Monthly cost limit in USD before triggering alert notifications"
  type        = string
  default     = "5.0"
}

variable "subscriber_emails" {
  description = "Email addresses to notify when forecasted or actual spend exceeds thresholds"
  type        = list(string)
}
