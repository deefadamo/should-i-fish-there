output "web_acl_arn" {
  description = "ARN to set as web_acl_id on the CloudFront distribution."
  value       = aws_wafv2_web_acl.this.arn
}
