# ADR 0002: Custom domain with an ACM certificate

- Status: accepted
- Date: 2026-12-31

## Context

The site was served only from its `cloudfront.net` hostname, whose default
certificate cannot enforce a TLS 1.2 minimum. The domain `shouldifishthere.au`
is registered at Porkbun and delegated to a Route 53 zone in `infra/dns.tf`.

## Decision

Serve the site at `https://shouldifishthere.au` and redirect `www` to it.

- **Certificate:** one ACM certificate in us-east-1 for both names, validated by
  DNS. ACM renews it as long as the validation records stay in place. The
  distribution takes the ARN from the validation resource, so it is never
  updated with a certificate that is not issued yet.
- **TLS:** SNI only, minimum policy `TLSv1.2_2021`.
- **Redirect:** a CloudFront Function on viewer request returns a 301 and keeps
  the path and query string. The target host is fixed in the code, so a request
  cannot redirect visitors to another site.
- **CAA:** only Amazon may issue certificates, and nobody may issue wildcards.
- **No email:** null MX, SPF `-all` and DMARC `p=reject`, for the domain and its
  subdomains, so receivers can reject mail forged from it.

## Free plan

The [plan documentation](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/flat-rate-pricing-plan.html)
allows one apex domain per plan and includes ACM certificates and CloudFront
Functions. It does not mention `www` or other subdomains; we infer that they
count under the same apex.

The owner attaches the hosted zone to the plan in the console, which covers the
zone fee. The Free plan allows 50 records per zone; we use about 12.

## Consequences and accepted risks

- **HSTS lasts a year.** Browsers that have visited will refuse plain HTTP, so
  the domain must keep serving a valid certificate.
- **The `cloudfront.net` hostname still serves the site.** It is kept as a
  fallback for testing and rollback. Whether the TLS minimum covers it is not
  documented.
- **DNS is not signed.** DNSSEC needs a paid KMS key and a DS record at the
  registrar. Revisit after launch.
- **The domain is a dependency.** Losing control of the Porkbun account or the
  zone means losing the site and the ability to issue certificates for it.
- **Certificates from other issuers are blocked** until the CAA record changes.
- **The deploy role cannot apply this.** It has no ACM or Route 53 permissions.
  The owner applies manually until those are added in `bootstrap/`.

## Rollback

- Redirect fault: remove the viewer-request association and apply. `www` then
  serves the site directly.
- Whole change: revert and apply. Both names stop resolving, and the
  `cloudfront.net` hostname still works. If ACM reports the certificate as in
  use, wait for CloudFront to finish deploying and apply again.

## Teardown

Follow the steps in [ADR 0001](0001-stage1-edge.md). Two of them exist because of
this change: detach the hosted zone from the Free plan, and remove the name server
delegation at Porkbun before the destroy. A delegation that points at a deleted
zone could let someone else take over the domain's DNS.
