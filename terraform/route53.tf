
resource "aws_route53_zone" "umami_zone" {
    name = var.domain_name
}