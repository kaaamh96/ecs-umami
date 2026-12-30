resource "aws_acm_certificate" "umami_cert" {
  domain_name       = "umami.kamsolutions.co"
  validation_method = "DNS"

  lifecycle {


    create_before_destroy = true
  }
  tags = {
    Name = "umami-cert"
  }
}