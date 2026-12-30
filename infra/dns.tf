# Registered at Porkbun, which delegates to this zone's name servers. Replacing
# the zone changes those name servers and takes the site offline until the
# delegation is updated.
resource "aws_route53_zone" "site" {
  #checkov:skip=CKV2_AWS_38:DNSSEC needs a paid KMS key and a DS record at the registrar, revisit after launch
  #checkov:skip=CKV2_AWS_39:Query logging deferred, the zone only serves public records
  name    = var.domain_name
  comment = "Public zone for the site"
}
