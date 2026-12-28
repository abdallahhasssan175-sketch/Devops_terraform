pipeline {
  agent any
  options { disableConcurrentBuilds() }
  parameters {
    choice(name: 'ENVIRONMENT', choices: ['dev','prod'])
    string(name: 'ALB_ROLE_ARN', defaultValue: '')
    string(name: 'AUTOSCALER_ROLE_ARN', defaultValue: '')
  }
  environment { AWS_REGION = 'us-east-1' }
  stages {
    stage('Plan') { steps { withCredentials([file(credentialsId: 'terraform-backend', variable: 'BACKEND')]) { sh '''
      set -eu
      terraform init -input=false -backend-config="$BACKEND"
      terraform workspace select "$ENVIRONMENT" || terraform workspace new "$ENVIRONMENT"
      terraform validate
      terraform plan -input=false -var-file="environments/$ENVIRONMENT.tfvars" -out=tfplan
      ''' } } }
    stage('Approve') { steps { input 'Apply reviewed infrastructure plan?' } }
    stage('Apply') { steps { sh 'terraform apply -input=false tfplan' } }
    stage('Add-ons') { steps { sh 'KUBECONFIG="$WORKSPACE/kubeconfig" bash scripts/addons.sh' } }
    stage('Outputs') { steps { sh 'terraform output -json > infrastructure.json'; archiveArtifacts artifacts: 'infrastructure.json' } }
  }
  post { always { sh 'rm -f tfplan kubeconfig' } }
}
