output "distribution_domain_name" {
  description = "Default CloudFront hostname."
  value       = aws_cloudfront_distribution.site.domain_name
}

output "distribution_id" {
  description = "CloudFront distribution ID."
  value       = aws_cloudfront_distribution.site.id
}

output "bucket_name" {
  description = "Name of the private site bucket."
  value       = aws_s3_bucket.site.id
}
