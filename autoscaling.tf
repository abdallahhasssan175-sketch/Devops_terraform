resource "aws_autoscaling_group_tag" "discovery" {
  for_each = toset(["k8s.io/cluster-autoscaler/enabled", "k8s.io/cluster-autoscaler/${local.name}"])
  autoscaling_group_name = module.eks.eks_managed_node_groups["workers"].node_group_autoscaling_group_names[0]
  tag {
    key = each.key
    value = "true"
    propagate_at_launch = false
  }
}
