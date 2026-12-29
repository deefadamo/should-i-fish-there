# No ARNs here: they contain the account ID, and plan output is public.

output "site_domain" {
  description = "Public hostname of the site."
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
