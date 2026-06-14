#Reference the existing wildcard certificate for mounam.site
data "aws_acm_certificate" "main" {
  domain      = "*.mounam.site"
  statuses    = ["ISSUED"]
  most_recent = true
}

#Reference the existing hosted zone
data "aws_route53_zone" "main" {
  name         = "mounam.site"
  private_zone = false
}
