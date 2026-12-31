output "distribution_domain_name" {
  description = "Default CloudFront hostname."
  value       = aws_cloudfront_distribution.site.domain_name
}

output "distribution_hosted_zone_id" {
  description = "Route 53 zone ID of CloudFront, for alias records."
  value       = aws_cloudfront_distribution.site.hosted_zone_id
}

output "distribution_id" {
  description = "CloudFront distribution ID."
  value       = aws_cloudfront_distribution.site.id
}

output "bucket_name" {
  description = "Name of the private site bucket."
  value       = aws_s3_bucket.site.id
}
