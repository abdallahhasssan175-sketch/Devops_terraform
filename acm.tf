variable "public_zone_id" { type = string }
resource "aws_acm_certificate" "app" {
  domain_name = var.domain
  validation_method = "DNS"
  lifecycle { create_before_destroy = true }
}
resource "aws_route53_record" "validation" {
  for_each = { for d in aws_acm_certificate.app.domain_validation_options : d.domain_name => d }
  zone_id = var.public_zone_id
  name = each.value.resource_record_name
  type = each.value.resource_record_type
  records = [each.value.resource_record_value]
  ttl = 60
  allow_overwrite = true
}
resource "aws_acm_certificate_validation" "app" {
  certificate_arn = aws_acm_certificate.app.arn
  validation_record_fqdns = [for r in aws_route53_record.validation : r.fqdn]
}
output "certificate_arn" { value = aws_acm_certificate_validation.app.certificate_arn }
output "private_zone_id" { value = aws_route53_zone.private.zone_id }
