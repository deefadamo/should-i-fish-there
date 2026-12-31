# Registered at Porkbun, which delegates to this zone's name servers. Replacing
# the zone changes those name servers and takes the site offline until the
# delegation is updated.
resource "aws_route53_zone" "site" {
  #checkov:skip=CKV2_AWS_38:DNSSEC needs a paid KMS key and a DS record at the registrar, revisit after launch
  #checkov:skip=CKV2_AWS_39:Query logging deferred, the zone only serves public records
  name    = var.domain_name
  comment = "Public zone for the site"
}

locals {
  www_domain = "www.${var.domain_name}"

  site_alias_records = {
    apex-a    = { name = var.domain_name, type = "A" }
    apex-aaaa = { name = var.domain_name, type = "AAAA" }
    www-a     = { name = local.www_domain, type = "A" }
    www-aaaa  = { name = local.www_domain, type = "AAAA" }
  }
}

# These reference the distribution, so they are created only after it is
# deployed with both names and the certificate.
resource "aws_route53_record" "site" {
  for_each = local.site_alias_records

  zone_id = aws_route53_zone.site.zone_id
  name    = each.value.name
  type    = each.value.type

  alias {
    name                   = module.site.distribution_domain_name
    zone_id                = module.site.distribution_hosted_zone_id
    evaluate_target_health = false
  }
}

# Only Amazon may issue certificates, and nobody may issue wildcards. Applies to
# subdomains too.
resource "aws_route53_record" "caa" {
  zone_id = aws_route53_zone.site.zone_id
  name    = var.domain_name
  type    = "CAA"
  ttl     = 3600
  records = [
    "0 issue \"amazon.com\"",
    "0 issuewild \";\"",
  ]
}

# The domain sends and receives no email. These three records say so, which
# makes mail forged from it easy to reject.
resource "aws_route53_record" "null_mx" {
  zone_id = aws_route53_zone.site.zone_id
  name    = var.domain_name
  type    = "MX"
  ttl     = 3600
  records = ["0 ."]
}

resource "aws_route53_record" "spf" {
  zone_id = aws_route53_zone.site.zone_id
  name    = var.domain_name
  type    = "TXT"
  ttl     = 3600
  records = ["v=spf1 -all"]
}

resource "aws_route53_record" "dmarc" {
  zone_id = aws_route53_zone.site.zone_id
  name    = "_dmarc.${var.domain_name}"
  type    = "TXT"
  ttl     = 3600
  records = ["v=DMARC1; p=reject; sp=reject; adkim=s; aspf=s"]
}
