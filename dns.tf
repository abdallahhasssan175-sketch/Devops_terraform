resource "aws_route53_zone" "private" {
  name = var.domain
  vpc { vpc_id = module.vpc.vpc_id }
}
