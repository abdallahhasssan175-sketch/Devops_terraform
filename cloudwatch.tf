resource "aws_cloudwatch_metric_alarm" "nodes" {
  alarm_name = "${local.name}-node-capacity"
  namespace = "AWS/AutoScaling"
  metric_name = "GroupInServiceInstances"
  dimensions = { AutoScalingGroupName = module.eks.eks_managed_node_groups["workers"].node_group_autoscaling_group_names[0] }
  statistic = "Minimum"
  period = 60
  evaluation_periods = 3
  threshold = var.min_nodes
  comparison_operator = "LessThanThreshold"
  treat_missing_data = "notBreaching"
}
