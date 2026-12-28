module "vpc" {
  source = "terraform-aws-modules/vpc/aws"
  version = "5.19.0"
  name = local.name
  cidr = var.cidr
  azs = ["${var.region}a", "${var.region}b"]
  public_subnets = [cidrsubnet(var.cidr,8,1),cidrsubnet(var.cidr,8,2)]
  private_subnets = [cidrsubnet(var.cidr,8,11),cidrsubnet(var.cidr,8,12)]
  enable_nat_gateway = true
  single_nat_gateway = terraform.workspace == "dev"
  one_nat_gateway_per_az = terraform.workspace == "prod"
  public_subnet_tags = { "kubernetes.io/role/elb" = "1" }
  private_subnet_tags = { "kubernetes.io/role/internal-elb" = "1" }
}
