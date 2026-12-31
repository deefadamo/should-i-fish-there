# Everything here must stay eligible for the CloudFront Free plan: AWS managed
# cache and response headers policies only, and nothing shared with another
# distribution. See docs/decisions/0001-stage1-edge.md.

locals {
  s3_origin_id = "site-bucket"
}

data "aws_cloudfront_cache_policy" "caching_optimized" {
  name = "Managed-CachingOptimized"
}

data "aws_cloudfront_response_headers_policy" "security_headers" {
  name = "Managed-SecurityHeadersPolicy"
}

resource "aws_cloudfront_origin_access_control" "site" {
  name                              = var.name
  description                       = "Signed access to the private site bucket"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# The managed headers policy has no CSP, and the Free plan does not allow a
# custom one. CloudFront skips this function when the origin returns 400 or more.
resource "aws_cloudfront_function" "csp" {
  name    = "${var.name}-csp"
  comment = "Adds the Content-Security-Policy header"
  runtime = "cloudfront-js-2.0"
  publish = true
  code    = file("${path.module}/functions/csp.js")
}

resource "aws_cloudfront_function" "redirect" {
  name    = "${var.name}-redirect"
  comment = "Redirects www to the apex domain"
  runtime = "cloudfront-js-2.0"
  publish = true
  code = templatefile("${path.module}/functions/redirect.js", {
    apex_domain = var.domain_name
  })
}

resource "aws_cloudfront_distribution" "site" {
  #checkov:skip=CKV_AWS_86:Access logs are not included in the CloudFront Free plan, see ADR 0001
  #checkov:skip=CKV_AWS_310:Single static origin, failover not justified for a personal site
  #checkov:skip=CKV_AWS_374:Public site, no geographic restriction intended
  #checkov:skip=CKV2_AWS_47:Log4j rules are attached via KnownBadInputs, the check also wants AnonymousIpList which blocks VPN users
  comment             = var.name
  aliases             = [var.domain_name, var.www_domain_name]
  enabled             = true
  is_ipv6_enabled     = true
  http_version        = "http2and3"
  default_root_object = "index.html"
  web_acl_id          = var.web_acl_arn

  # Cheaper price classes leave out the Australian edge locations.
  price_class = "PriceClass_All"

  origin {
    origin_id                = local.s3_origin_id
    domain_name              = aws_s3_bucket.site.bucket_regional_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.site.id
  }

  default_cache_behavior {
    target_origin_id           = local.s3_origin_id
    viewer_protocol_policy     = "redirect-to-https"
    allowed_methods            = ["GET", "HEAD"]
    cached_methods             = ["GET", "HEAD"]
    compress                   = true
    cache_policy_id            = data.aws_cloudfront_cache_policy.caching_optimized.id
    response_headers_policy_id = data.aws_cloudfront_response_headers_policy.security_headers.id

    function_association {
      event_type   = "viewer-request"
      function_arn = aws_cloudfront_function.redirect.arn
    }

    function_association {
      event_type   = "viewer-response"
      function_arn = aws_cloudfront_function.csp.arn
    }
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn      = var.certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }
}
