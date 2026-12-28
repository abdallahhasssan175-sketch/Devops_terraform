resource "aws_opensearchserverless_security_policy" "encryption" {
  name = "${local.name}-vectors"
  type = "encryption"
  policy = jsonencode({Rules=[{ResourceType="collection",Resource=["collection/${local.name}-vectors"]}],AWSOwnedKey=true})
}
resource "aws_security_group" "vector_endpoint" {
  name = "${local.name}-vector-endpoint"
  vpc_id = module.vpc.vpc_id
  ingress {
    from_port = 443
    to_port = 443
    protocol = "tcp"
    security_groups = [module.eks.node_security_group_id]
  }
}
resource "aws_opensearchserverless_vpc_endpoint" "vector" {
  name = "${local.name}-vectors"
  vpc_id = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets
  security_group_ids = [aws_security_group.vector_endpoint.id]
}
resource "aws_opensearchserverless_security_policy" "network" {
  name = "${local.name}-vectors"
  type = "network"
  policy = jsonencode([{Rules=[{ResourceType="collection",Resource=["collection/${local.name}-vectors"]}],AllowFromPublic=false,SourceVPCEs=[aws_opensearchserverless_vpc_endpoint.vector.id]}])
}
resource "aws_opensearchserverless_collection" "vector" {
  name = "${local.name}-vectors"
  type = "VECTORSEARCH"
  standby_replicas = terraform.workspace == "prod" ? "ENABLED" : "DISABLED"
  depends_on = [aws_opensearchserverless_security_policy.encryption,aws_opensearchserverless_security_policy.network]
}
resource "aws_opensearchserverless_access_policy" "agent" {
  name = "${local.name}-vectors"
  type = "data"
  policy = jsonencode([{Principal=[aws_iam_role.agent.arn],Rules=[{ResourceType="collection",Resource=["collection/${local.name}-vectors"],Permission=["aoss:DescribeCollectionItems"]},{ResourceType="index",Resource=["index/${local.name}-vectors/research"],Permission=["aoss:CreateIndex","aoss:DescribeIndex","aoss:ReadDocument","aoss:WriteDocument"]}]}])
}
module "documents" {
  source = "./modules/documents"
  name = local.name
}
resource "aws_iam_role_policy" "vector" {
  role = aws_iam_role.agent.id
  policy = jsonencode({Version="2012-10-17",Statement=[{Effect="Allow",Action=["aoss:APIAccessAll"],Resource=aws_opensearchserverless_collection.vector.arn},{Effect="Allow",Action=["s3:GetObject","s3:PutObject"],Resource="${module.documents.arn}/research/*"},{Effect="Allow",Action=["bedrock:InvokeModel"],Resource="arn:aws:bedrock:${var.region}::foundation-model/amazon.titan-embed-text-v2:0"}]})
}
output "vector_endpoint" { value = aws_opensearchserverless_collection.vector.collection_endpoint }
output "documents_bucket" { value = module.documents.id }
