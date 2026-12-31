variable "region" {
  description = "Home region for everything except the CloudFront web ACL and certificate."
  type        = string
  default     = "ap-southeast-2"
}

variable "project" {
  description = "Project name, used as the resource name prefix."
  type        = string
  default     = "should-i-fish-there"
}

variable "env" {
  description = "Environment name."
  type        = string
  default     = "prod"
}

variable "owner" {
  description = "Value of the Owner tag."
  type        = string
  default     = "deefadamo"
}

variable "waf_rate_limit" {
  description = "Requests allowed per source IP in a 5 minute window before WAF blocks it."
  type        = number
  default     = 1000
}

variable "domain_name" {
  description = "Apex domain of the site."
  type        = string
  default     = "shouldifishthere.au"
}
