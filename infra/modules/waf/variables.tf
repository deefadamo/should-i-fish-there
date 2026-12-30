variable "name" {
  description = "Web ACL name, also used as the metric name prefix."
  type        = string
}

variable "rate_limit" {
  description = "Requests allowed per source IP in a 5 minute window."
  type        = number

  validation {
    condition     = var.rate_limit >= 10
    error_message = "AWS WAF does not accept a rate limit below 10."
  }
}
