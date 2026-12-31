# No ARNs here: they contain the account ID, and plan output is public.

output "site_domain" {
  description = "Default CloudFront hostname, a fallback for testing."
  value       = module.site.distribution_domain_name
}

output "distribution_id" {
  description = "CloudFront distribution ID, for cache invalidations."
  value       = module.site.distribution_id
}

output "site_bucket" {
  description = "Bucket that holds the static files."
  value       = module.site.bucket_name
}

output "name_servers" {
  description = "Name servers to set at the registrar."
  value       = aws_route53_zone.site.name_servers
}
