variable "region" {
  type = string
  default = "us-east-1"
}
variable "kubernetes_version" {
  type = string
  default = "1.34"
}
variable "cidr" {
  type = string
}
variable "domain" {
  type = string
}
variable "admin_cidrs" {
  type = list(string)
}
variable "instance_type" {
  type = string
}
variable "min_nodes" {
  type = number
}
variable "max_nodes" {
  type = number
}
variable "retention" {
  type = number
}
variable "model_arns" {
  type = list(string)
  default = []
}
variable "alb_dns" {
  type = string
  default = ""
}
variable "alb_zone_id" {
  type = string
  default = ""
}
