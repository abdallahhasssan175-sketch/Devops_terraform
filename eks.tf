module "eks" {
  source = "terraform-aws-modules/eks/aws"
  version = "20.37.2"
  cluster_name = local.name
  cluster_version = var.kubernetes_version
  vpc_id = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets
  cluster_endpoint_public_access = true
  cluster_endpoint_private_access = true
  cluster_endpoint_public_access_cidrs = var.admin_cidrs
  enable_cluster_creator_admin_permissions = true
  cluster_enabled_log_types = ["api","audit","authenticator","controllerManager","scheduler"]
  cloudwatch_log_group_retention_in_days = var.retention
  cluster_addons = {
    eks-pod-identity-agent = { before_compute = true }
    coredns = {}
    amazon-cloudwatch-observability = {}
    kube-proxy = {}
    vpc-cni = { before_compute = true }
  }
  eks_managed_node_groups = {
    workers = {
      instance_types = [var.instance_type]
      iam_role_additional_policies = { CloudWatchAgentServerPolicy = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy" }
      min_size = var.min_nodes
      max_size = var.max_nodes
      desired_size = var.min_nodes
    }
  }
}
