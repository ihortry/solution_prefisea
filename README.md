# solution_prefisea

A small website that runs on Kubernetes in AWS. When the code of the apps or the Helm chart changes on `main`, the new version goes online by itself.

**Website:** offline since 29 December 2026. I deleted everything on AWS to stop the costs. To put it online again, follow [How to run it](#how-to-run-it). It will get a new address.

## How a visitor reaches the app

```mermaid
flowchart LR
    Visitor -->|port 80| LB["Load balancer"]
    LB -->|port 30080| Frontend["Frontend (Nginx)"]
    Frontend -->|port 3000| Backend["Backend (Rust)"]
```

The frontend shows a static page. The backend has one address, `GET /api/hello`, which returns a greeting.

## How a new version goes online

```mermaid
flowchart LR
    Push["Push to main"] --> Checks["Run the checks"]
    Checks -->|pass| Images["Build and upload images"]
    Images --> Helm["Helm updates the cluster"]
    Helm --> Online["New version online"]
    Checks -->|fail| Stop["Stop: the old version stays online"]
```

A deploy starts when `backend/`, `frontend/` or `chart/` changes.

## What is in each folder

| Folder | What it does |
|---|---|
| `backend/` | Rust app |
| `frontend/` | Web page and Nginx settings |
| `chart/` | Helm chart that installs both apps |
| `terraform/` | Creates the cluster, load balancer and image storage on AWS |
| `.github/workflows/` | Checks and deploys the code |

## How to run it

You need Terraform, the AWS CLI, `kubectl` and the GitHub CLI (`gh`). Log in to AWS and GitHub first.

The AWS account must already have GitHub as an OIDC identity provider. To use another repository, change its name and ID numbers in `terraform/github.tf`. That repository must also use GitHub's immutable OIDC subject, which adds the ID numbers to the login. To check, run this command and look for `"use_immutable_subject":true`:

```bash
gh api repos/OWNER/REPO/actions/oidc/customization/sub
```

**This costs about $0.21 per hour before tax, until you delete it.**

1. Create everything on AWS:

   ```bash
   terraform -chdir=terraform init
   terraform -chdir=terraform apply
   ```

2. Connect to the cluster and create a namespace for the apps:

   ```bash
   aws eks update-kubeconfig --name demo --region eu-central-1
   kubectl create namespace demo
   ```

3. Tell GitHub which AWS role to use:

   ```bash
   gh variable set AWS_ROLE_ARN --body "$(terraform -chdir=terraform output -raw github_role_arn)"
   ```

4. Start the first deploy:

   ```bash
   gh workflow run deploy.yml --ref main
   ```

5. When the deploy is green on the Actions page, get the website address and open it:

   ```bash
   terraform -chdir=terraform output -raw website_url
   ```

## How to delete it

Delete the variable first, so GitHub stops deploying. Then delete everything on AWS:

```bash
gh variable delete AWS_ROLE_ARN
terraform -chdir=terraform destroy
```
