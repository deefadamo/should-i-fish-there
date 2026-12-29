# ADR 0001: Static edge on the CloudFront Free plan

- Status: accepted
- Date: 2026-12-29

## Context

Stage 1 puts a private S3 site behind CloudFront and AWS WAF. The site is
personal and low traffic, but internet-facing, so an attacker can drive up
usage charges.

Pay-as-you-go costs about USD 9 per month for the web ACL and its four rules
(about USD 7.30 per protected distribution from 1 February 2027), plus usage.
The CloudFront Free flat-rate plan costs USD 0, includes WAF and has no overage
charges. Its allowance is 1M requests and 100 GB per month.

## Decision

Use the Free plan. The owner subscribes in the console after the first apply.

The subscription is not managed in Terraform. The provider supports it
(`aws_pricingplanmanager_subscription`) and the org SCP allows Pricing Plan
Manager in us-east-1, but the CI roles have no `pricingplanmanager`
permissions. A one-off console step avoids widening them.

To stay eligible, the design keeps to these limits:

| Free plan limit | What we do |
|---|---|
| No custom response headers policy | AWS managed `SecurityHeadersPolicy` |
| No custom cache policy | AWS managed `CachingOptimized` |
| 5 WAF rules, managed groups included | 4 rules, one spare |
| 5 cache behaviours | 1 behaviour |
| Resources not shared with other distributions | Own web ACL and function |

The managed headers policy has no Content-Security-Policy, so a CloudFront
Function adds it on viewer response.

## Accepted risks

- **No access logs and no WAF logs.** The Free plan does not include them.
  Investigation relies on CloudWatch metrics and WAF sampled requests, which
  cover only a sample of recent traffic. Revisit when the API or agent is added.
- **No TLS 1.2 minimum.** The default CloudFront certificate cannot enforce
  one. Accepted until there is a custom domain.
- **No CSP on error responses.** CloudFront does not run viewer-response
  functions when the origin returns 400 or higher.
- **Traffic above the allowance.** There are no overage charges, but AWS may
  degrade delivery after sustained excess.
- **Pay-as-you-go until subscribed.** WAF and usage charges apply from the first
  apply until the plan is active. An AWS Budgets alert is in place.

## What an attacker can still reach

- Any object in the bucket, through CloudFront, if they know or guess its key.
  Upload only public files.
- The public `cloudfront.net` hostname. A distributed flood can stay under the
  per-IP rate limit of 1,000 requests per 5 minutes.

Direct S3 requests from the internet are denied. Principals in the account with
S3 permissions can still read and write the bucket.

## Teardown

CloudFront refuses to delete a distribution, or remove its web ACL, while a plan
is active. The order matters:

1. Cancel the Free plan in the CloudFront console. Free plans end immediately.
2. Empty the site bucket, including all object versions and delete markers.
   `force_destroy` is off on purpose.
3. Run `terraform destroy` in `infra/`.

This procedure has not been tested yet.
