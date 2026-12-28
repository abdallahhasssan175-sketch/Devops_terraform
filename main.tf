locals {
  name = "rag-${terraform.workspace}"
}
resource "terraform_data" "environment_guard" {
  lifecycle {
    precondition {
      condition = contains(["dev", "prod"], terraform.workspace)
      error_message = "Select dev or prod, never default."
    }
  }
}
