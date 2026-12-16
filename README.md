# AWS infrastructure

This repository provisions the AWS environment for the Todo application. Terraform creates a VPC, an EKS cluster and managed node group, ECR repositories, a private Jenkins EC2 instance, and the IAM roles and EKS add-ons used by the cluster. Argo CD deploys the Kubernetes manifests from this repository; Jenkins builds and publishes immutable images, then updates the GitOps image tags.

## Requirements

- Terraform 1.9 or newer and AWS provider 6.x
- AWS CLI v2, with credentials allowed to create the resources in this configuration
- `kubectl`, Helm, Git, and Kustomize for cluster setup and administration
- AWS Session Manager plugin to connect to the private Jenkins instance

## Provision AWS resources

1. Authenticate with the intended AWS account and confirm the identity:

   ```bash
   aws sts get-caller-identity
   ```

2. Copy `terraform/environments/prod/terraform.tfvars.example` to `terraform/environments/prod/terraform.tfvars`. Set `aws_region`, your 12-digit `aws_account_id`, and `operator_cidr` to your public IPv4 address with a `/32` mask. Review the project name and sizing. The example enables a NAT Gateway; it has ongoing AWS charges. Setting `enable_nat_gateway = false` avoids that charge but leaves private-subnet instances without outbound internet unless you provide another egress path.

3. From `terraform/environments/prod`, initialize, review, and apply:

   ```bash
   terraform init
   terraform plan
   terraform apply
   ```

The Terraform state is local by default. Configure protected remote state before collaborating or running Terraform from multiple machines. The `jenkins_namespace` input is exposed as an output for reference; Terraform does not create that Kubernetes namespace.

Useful outputs:

```bash
terraform output
terraform output -raw eks_cluster_name
terraform output -raw jenkins_instance_id
```

The EKS public API is restricted to `operator_cidr`. Connect from an allowed address and configure `kubectl`:

```bash
aws eks update-kubeconfig \
  --region "$(terraform output -raw aws_region)" \
  --name "$(terraform output -raw eks_cluster_name)"
kubectl get nodes
```

## Jenkins access and application CI

Jenkins is installed on a private EC2 instance with no public IP or inbound security-group rules. Its instance profile grants SSM access and push permissions to the two ECR repositories. Access it through Systems Manager port forwarding (the AWS CLI Session Manager plugin and `ssm:StartSession` permission are required):

```bash
aws ssm start-session \
  --target "$(terraform output -raw jenkins_instance_id)" \
  --document-name AWS-StartPortForwardingSession \
  --parameters '{"portNumber":["8080"],"localPortNumber":["8080"]}' \
  --region "$(terraform output -raw aws_region)"
```

Open `http://localhost:8080` while the session is active. Complete Jenkins’ initial setup and install the Pipeline, Git, and GitHub-related plugins required by the app repository’s `Jenkinsfile`. Configure the GitHub credential ID `sd6205-ops-github` with permission to push to this repository, then create a Pipeline or Multibranch Pipeline for the app repository’s `main` branch. The Jenkinsfile runs tests, builds images tagged with the source commit SHA, pushes them to ECR, and commits the new image references to `kubernetes/eks/kustomization.yaml`. GitHub webhooks cannot reach this private Jenkins host unless you configure a secure relay; builds can be started manually or with a separately configured polling mechanism.

## Install Argo CD and deploy the application

The Terraform root does not install Argo CD or create the application namespace. Configure `kubectl` for EKS, then install Argo CD:

```bash
helm repo add argo https://argoproj.github.io/argo-helm
helm repo update
helm upgrade --install argo-cd argo/argo-cd \
  --namespace argocd --create-namespace \
  --values argocd/install/chart-values.yaml
```

Before creating the Argo CD Application, create the MongoDB Secret in `msa-gitops`. Use matching credentials and URL-encode the password in `MONGODB_URI`; keep secret values out of Git:

```bash
kubectl create namespace msa-gitops
kubectl -n msa-gitops create secret generic app-mongo \
  --from-literal=MONGO_INITDB_ROOT_USERNAME='<mongo-user>' \
  --from-literal=MONGO_INITDB_ROOT_PASSWORD='<mongo-password>' \
  --from-literal=MONGODB_URI='mongodb://<mongo-user>:<url-encoded-password>@mongo:27017/TodoApp?authSource=admin'
```

Apply the Argo CD project and application:

```bash
kubectl apply -f argocd/applications/project.yaml
kubectl apply -f argocd/applications/app.yaml
```

The Application tracks the `main` branch and `kubernetes/eks`; automated sync and pruning are enabled. The EBS CSI add-on and `todo-gp3` StorageClass provide persistent MongoDB storage.

## Monitoring

The `ServiceMonitor` requires the Prometheus Operator CRDs. Create the `monitoring` namespace and Grafana admin Secret before installing the chart because the values file references an existing Secret:

```bash
kubectl create namespace monitoring
kubectl -n monitoring create secret generic grafana-admin \
  --from-literal=admin-user=admin \
  --from-literal=admin-password='<strong-password>'
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm upgrade --install prometheus prometheus-community/kube-prometheus-stack \
  --namespace monitoring \
  --values kubernetes/eks/monitoring/prometheus/eks/values.yaml \
  --values kubernetes/eks/monitoring/grafana/values.yaml \
  --wait
```

Verify the ServiceMonitor CRD and application monitor:

```bash
kubectl get crd servicemonitors.monitoring.coreos.com
kubectl get servicemonitor -A
```

## Tear down

Delete Argo CD applications and manually installed chart releases before running `terraform destroy` from `terraform/environments/prod`. Review the destroy plan carefully; it removes the EKS cluster, ECR repositories, VPC, Jenkins instance, and other provisioned resources. Back up any data that must be retained.
