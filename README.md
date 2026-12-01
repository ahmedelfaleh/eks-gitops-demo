# EKS + Terraform + Argo CD (GitOps) demo

A small, production-style starting point: **Terraform** builds the network and an **Amazon EKS**
cluster, installs **Argo CD**, and from then on **Git is the source of truth** for everything that
runs in the cluster.

## What it shows

- VPC across 3 availability zones (private subnets for nodes, public subnets for load balancers)
- EKS with a managed node group (Amazon Linux 2023) and core add-ons, access via EKS access entries
- Argo CD installed with Helm from Terraform, then an **app of apps** that syncs `gitops/apps`
- A sample workload deployed only through Git: non-root container, probes, resource requests,
  zone spreading, PodDisruptionBudget
- CI on every push: `terraform fmt` / `validate` and Kubernetes schema checks (kubeconform)

## Screenshots

Argo CD after `terraform apply`: the sample app synced from Git, all resources healthy.

![Argo CD hello app synced and healthy](docs/images/argocd-hello.png)

GitOps in action: `replicas: 2` changed to `3` in Git and pushed. Argo CD synced the new commit
and created the third pod with no `kubectl apply`.

![Argo CD scaling the app to 3 replicas after a git push](docs/images/argocd-gitops-scale.png)

Tested on EKS 1.35 with Argo CD v3.6 (argo-cd chart 10.20.2): 62 resources created and destroyed
cleanly.

## Architecture

```mermaid
flowchart LR
  dev[Engineer] -- git push --> repo[(GitHub repo)]
  repo -- CI: fmt, validate, kubeconform --> ci[GitHub Actions]
  dev -- terraform apply --> aws

  subgraph aws[AWS account]
    subgraph vpc[VPC - 3 AZs]
      nat[NAT gateway]
      subgraph eks[EKS cluster]
        argocd[Argo CD]
        app[hello app]
      end
    end
  end

  argocd -- pulls desired state --> repo
  argocd -- syncs --> app
```

## Layout

```
terraform/          VPC, EKS, Argo CD and the root app (Terraform)
gitops/apps/        Argo CD Applications (app of apps children)
gitops/workloads/   Kubernetes manifests (Kustomize)
.github/workflows/  CI checks
```

## Run it

Requirements: Terraform >= 1.6, AWS CLI v2 with credentials for **your own** AWS account, kubectl.

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars   # set gitops_repo_url to your fork
terraform init
terraform plan
terraform apply                                 # ~15 minutes

$(terraform output -raw configure_kubectl)
kubectl -n argocd get applications              # root and hello: Synced / Healthy
```

Argo CD UI: `kubectl -n argocd port-forward svc/argocd-server 8080:80`, then open
http://localhost:8080 (user `admin`, password from `terraform output -raw argocd_admin_password`).

GitOps in action: change `replicas` in `gitops/workloads/hello/deployment.yaml`, push, and watch
Argo CD roll it out with no `kubectl apply`.

## Cost and cleanup

Roughly **USD 0.25 per hour** while running (EKS control plane, 2 × t3.medium, 1 NAT gateway).
Destroy it when you are done:

```bash
terraform destroy
```

The sample app uses a ClusterIP service on purpose, so no cloud load balancer is left behind.

## Production notes

This is a demo. For production I would add: remote state in S3 with locking, a private API
endpoint, one NAT gateway per AZ, Karpenter or Cluster Autoscaler, ingress with TLS
(AWS Load Balancer Controller + cert-manager), External Secrets, Prometheus/Grafana, and Argo CD
SSO with RBAC.
