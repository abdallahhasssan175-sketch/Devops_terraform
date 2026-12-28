resource "aws_iam_role" "agent" {
  name = "${local.name}-agent"
  assume_role_policy = jsonencode({Version="2012-10-17",Statement=[{Effect="Allow",Principal={Service="pods.eks.amazonaws.com"},Action=["sts:AssumeRole","sts:TagSession"]}]})
}
resource "aws_iam_role_policy" "bedrock" {
  count = length(var.model_arns)>0 ? 1 : 0
  role = aws_iam_role.agent.id
  policy = jsonencode({Version="2012-10-17",Statement=[{Effect="Allow",Action=["bedrock:InvokeModel"],Resource=var.model_arns}]})
}
resource "aws_eks_pod_identity_association" "agent" {
  cluster_name = module.eks.cluster_name
  namespace = "agents"
  service_account = "ai-agent"
  role_arn = aws_iam_role.agent.arn
}
