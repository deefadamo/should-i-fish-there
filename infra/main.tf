module "waf" {
  source = "./modules/waf"

  # The module uses its default provider, so it still validates on its own.
  providers = {
    aws = aws.us_east_1
  }

  name       = "${var.project}-${var.env}-edge"
  rate_limit = var.waf_rate_limit
}

module "site" {
  source = "./modules/site"

  name          = "${var.project}-${var.env}-site"
  bucket_prefix = "${var.project}-site-"
  web_acl_arn   = module.waf.web_acl_arn

  domain_name     = var.domain_name
  www_domain_name = local.www_domain
  certificate_arn = aws_acm_certificate_validation.site.certificate_arn
}
