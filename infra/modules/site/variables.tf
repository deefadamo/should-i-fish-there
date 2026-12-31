variable "name" {
  description = "Name for the CloudFront resources."
  type        = string
}

variable "bucket_prefix" {
  description = "Prefix of the generated bucket name. The CI roles are scoped to it."
  type        = string
}

variable "web_acl_arn" {
  description = "ARN of the CLOUDFRONT-scope WAF web ACL."
  type        = string
}

variable "domain_name" {
  description = "Apex domain, the canonical hostname of the site."
  type        = string
}

variable "www_domain_name" {
  description = "www hostname, redirected to the apex."
  type        = string
}

variable "certificate_arn" {
  description = "ARN of an issued ACM certificate in us-east-1 that covers both names."
  type        = string
}
