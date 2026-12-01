variable "region" {
  description = "AWS region for all resources."
  type        = string
  default     = "eu-west-1"
}

variable "name" {
  description = "Name prefix for the VPC and the EKS cluster."
  type        = string
  default     = "eks-gitops-demo"
}

variable "kubernetes_version" {
  description = "EKS Kubernetes version. Check supported ones with: aws eks describe-cluster-versions"
  type        = string
  default     = "1.35"
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC."
  type        = string
  default     = "10.20.0.0/16"
}

variable "node_instance_types" {
  description = "Instance types of the managed node group."
  type        = list(string)
  default     = ["t3.medium"]
}

variable "node_desired_size" {
  description = "Desired number of worker nodes."
  type        = number
  default     = 2
}

variable "gitops_repo_url" {
  description = "Public Git URL that Argo CD syncs from (this repository)."
  type        = string
}

variable "gitops_target_revision" {
  description = "Branch, tag or commit that Argo CD tracks."
  type        = string
  default     = "main"
}

variable "argocd_chart_version" {
  description = "argo-cd Helm chart version. Check with: helm search repo argo/argo-cd"
  type        = string
  default     = "10.20.2"
}

variable "argocd_apps_chart_version" {
  description = "argocd-apps Helm chart version. Check with: helm search repo argo/argocd-apps"
  type        = string
  default     = "2.0.10"
}
