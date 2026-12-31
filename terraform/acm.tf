#I want a TLS certificate for umami.kamsolutions.co."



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

# take cname info given by acm and create dns record in my hosted zone to prove i own domain


resource "aws_route53_record" "umami_cert_validation" {
  for_each = {
    for dvo in aws_acm_certificate.umami_cert.domain_validation_options :
    dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = aws_route53_zone.umami_zone.zone_id
}


# validate using dns record above and give me my cert wait till verified

resource "aws_acm_certificate_validation" "umami_cert_validation" {
  certificate_arn         = aws_acm_certificate.umami_cert.arn
  validation_record_fqdns = [for record in aws_route53_record.umami_cert_validation : record.fqdn]
}