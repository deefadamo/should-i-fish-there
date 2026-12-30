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
