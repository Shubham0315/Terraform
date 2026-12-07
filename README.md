# 🌍 Terraform: Infrastructure as Code, Learned by Building

A hands-on, day-by-day journey through **Terraform on AWS**, from your first `terraform apply` to modules, remote state, workspaces, provisioners and secrets management with HashiCorp Vault.

Every topic has working `.tf` code, a step-by-step walkthrough with screenshots, and the *why* behind each concept, written the way I'd explain it to a teammate. It also includes a Terraform interview-prep section and a set of ready-to-use reference snippets.

![Terraform](https://img.shields.io/badge/Terraform-IaC-7B42BC?logo=terraform&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-Cloud-FF9900?logo=amazonaws&logoColor=white)
![Vault](https://img.shields.io/badge/HashiCorp-Vault-000000?logo=vault&logoColor=white)
![Status](https://img.shields.io/badge/Status-Actively%20Updated-brightgreen)

---

## 📑 Table of Contents

- [Why Terraform?](#-why-terraform)
- [Learning Path at a Glance](#-learning-path-at-a-glance)
- [Repository Structure](#-repository-structure)
- [Topics Covered](#-topics-covered)
  - [Day 1: Terraform Basics](#day-1--terraform-basics)
  - [Day 2: Providers, Variables & Conditions](#day-2--providers-variables--conditions)
  - [Day 3: Modules](#day-3--modules)
  - [Day 4: State Management & Remote Backend](#day-4--state-management--remote-backend)
  - [Day 5: Provisioners](#day-5--provisioners)
  - [Day 6: Workspaces](#day-6--workspaces)
  - [Day 7: Secrets Management with Vault](#day-7--secrets-management-with-hashicorp-vault)
  - [Registry Modules](#-registry-modules)
  - [Quick-Reference Snippets (Resources)](#-quick-reference-snippets-resources)
  - [Interview Prep](#-interview-prep)
- [Terraform Command Cheat Sheet](#-terraform-command-cheat-sheet)
- [Getting Started](#-getting-started)
- [Best Practices Highlighted](#-best-practices-highlighted)
- [Tech Stack](#-tech-stack)
- [Author](#-author)

---

## 🤔 Why Terraform?

Creating one S3 bucket in the AWS console is easy. Creating hundreds, or an entire VPC with subnets, route tables and gateways, is slow and error-prone. Scripts and CLI calls help, but need programming knowledge. Cloud-native tools like **AWS CloudFormation** and **Azure ARM** automate infrastructure, but each is tied to one cloud.

**Terraform** gives us one universal approach:

- **One tool, any cloud:** the same workflow for AWS, Azure, GCP and more.
- **Infrastructure as Code:** infrastructure is written in declarative **HCL** and version-controlled in Git.
- **API as Code:** Terraform translates HCL into the cloud provider's API calls for you.
- **Predictable changes:** `terraform plan` shows exactly what will change *before* anything is touched.

---

## 🗺️ Learning Path at a Glance

| Day | Topic | Core Question It Answers |
|:---:|-------|--------------------------|
| 1 | [Basics](#day-1--terraform-basics) | How do I create my first resource with code? |
| 2 | [Providers, Variables, Conditions](#day-2--providers-variables--conditions) | How do I make code reusable and target multiple regions/clouds? |
| 3 | [Modules](#day-3--modules) | How do I stop writing a "monolith" Terraform project? |
| 4 | [State & Remote Backend](#day-4--state-management--remote-backend) | How does Terraform remember what it built, and how do teams share it safely? |
| 5 | [Provisioners](#day-5--provisioners) | How do I deploy an app onto a server I just created? |
| 6 | [Workspaces](#day-6--workspaces) | How do I manage dev/stage/prod with one codebase? |
| 7 | [Vault](#day-7--secrets-management-with-hashicorp-vault) | How do I keep secrets out of my code? |

---

## 📂 Repository Structure

```text
Terraform/
├── Day1-Basics/                          # First EC2 instance, init → plan → apply → destroy
├── Day2-Providers,Variables,Conditions/  # Multi-region, multi-cloud, variables, tfvars, ternary conditions
├── Day3-Modules/                         # Building and consuming a reusable EC2 module
├── Day4-Tfstate/                         # State file, S3 remote backend, DynamoDB locking
├── Day5-Provisioners/                    # VPC + EC2 + Flask app deployed with file & remote-exec
├── Day6-Workspaces/                      # dev / stage / prod using terraform workspaces
├── Day7-Vaults/                          # HashiCorp Vault + AppRole + Terraform integration
├── Modules/                              # Using official terraform-aws-modules (VPC, EC2, S3, Lambda, EKS)
├── Resources/                            # Quick-reference snippets: locals, lifecycle, depends_on, etc.
├── InterviewQuestions.md                 # Terraform interview Q&A
├── Terraform Interview.pdf               # Interview notes (PDF)
├── VPC.tf                                # Standalone VPC example
└── README.md
```

---

## 📚 Topics Covered

### Day 1 · Terraform Basics
📁 [`Day1-Basics`](./Day1-Basics)

**What it's about:** getting set up and creating the first piece of infrastructure.

- Why IaC exists and where Terraform fits against CloudFormation and ARM
- Setting up **GitHub Codespaces** with a dev container (Terraform + AWS CLI)
- Authenticating Terraform with AWS through access keys
- Writing a first `main.tf`: **provider** block + **resource** block (EC2 instance)
- The core workflow: **`init` → `plan` → `apply` → `destroy`**
- A first look at the **state file** (`terraform.tfstate`) and why Terraform needs it

```hcl
provider "aws" {
  region = "us-east-1"
}

resource "aws_instance" "example" {
  ami           = "ami-xxxxxxxx"
  instance_type = "t2.micro"
}
```

---

### Day 2 · Providers, Variables & Conditions
📁 [`Day2-Providers,Variables,Conditions`](./Day2-Providers%2CVariables%2CConditions)

**What it's about:** making Terraform code flexible, reusable and environment-aware.

**Providers.** Plugins that tell Terraform *where* and *how* to create resources.
- Official (AWS, Azure, GCP), Partner (Oracle, Alibaba) and Community providers
- **Multi-region:** two `provider` blocks with `alias`, selected per resource using `provider = aws.<alias>`
- **Multi-cloud:** separate providers (e.g. `aws` + `azurerm`) in `provider.tf`, resources in `main.tf`

**Variables.** Stop hardcoding AMIs and instance types.
- **Input variables** to parameterise configs, **output variables** to expose values such as an instance's public IP
- Clean project layout: `provider.tf`, `input.tf`, `output.tf`, `main.tf`, `terraform.tfvars`
- **`terraform.tfvars`** to separate values from logic, plus custom files via `-var-file=dev.tfvars`

**Conditional expressions.** Environment-specific behaviour using the ternary form:
```hcl
condition ? true_value : false_value
```
Example: allow SSH from a prod CIDR when `env == "prod"`, else from a dev CIDR.

---

### Day 3 · Modules
📁 [`Day3-Modules`](./Day3-Modules)

**What it's about:** avoiding the "monolith Terraform project", the same problem microservices solved for applications.

Putting VPC, EC2, load balancers, Lambda and S3 in one project means hard-to-locate bugs, unclear ownership, painful maintenance and difficult testing. **Modules** break infrastructure into small, reusable units.

| Benefit | Meaning |
|---------|---------|
| Modularity | Break infra into smaller components |
| Reusability | Write once, share with other teams and projects |
| Versioning | Manage updates and changes safely |
| Abstraction | Hide the complexity of underlying resources |
| Scalability | Manage growth without chaos |
| Security | Bake in compliance and best practices |

**Hands-on flow:**
1. Build an EC2 project with `main.tf`, `variables.tf`, `outputs.tf` and `terraform.tfvars`
2. Move it into `modules/ec2_instance/`
3. Consume it from a root `main.tf` with a tiny `module` block (`source`, `ami`, `instance_type`)

```hcl
module "ec2_instance" {
  source        = "./modules/ec2_instance"
  ami           = var.ami
  instance_type = var.instance_type
}
```

Also covers the public **Terraform Registry** (like Docker Hub for modules) and organisations' private module repos.

---

### Day 4 · State Management & Remote Backend
📁 [`Day4-Tfstate`](./Day4-Tfstate)

**What it's about:** the "heart of Terraform", how it remembers what it built.

- **Why state matters:** without it Terraform can't tell that an instance already exists, so it can't update or destroy correctly
- **Risks of local state:** it can hold sensitive data, and keeping it in Git is dangerous
- **Remote backend:** store state in an **S3 bucket** with restricted access instead of on a laptop or in Git
- **State locking:** use a **DynamoDB** table so only one person can `apply` at a time
- Team workflow: clone → change → apply (state auto-updates in S3) → raise PR

```hcl
terraform {
  backend "s3" {
    bucket         = "<your-bucket>"
    key            = "path/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-lock"
  }
}
```

> 💡 Create the S3 bucket and DynamoDB table first (`apply`), then add the backend block and re-run `init` to migrate the state.

---

### Day 5 · Provisioners
📁 [`Day5-Provisioners`](./Day5-Provisioners)

**What it's about:** going beyond *creating* infrastructure to *deploying an application onto it*, with zero manual steps.

**Project:** a dev team hands over a Flask `app.py`. Terraform builds everything needed to run it:
`VPC → Subnet → Internet Gateway → Route Table → Security Group (80, 22) → Key Pair → EC2 → app deployed`

**Provisioner types:**

| Provisioner | What it does |
|-------------|--------------|
| `file` | Copies files from local to the remote machine (e.g. `app.py`) |
| `remote-exec` | Runs commands on the remote machine (install Python, start the app) |
| `local-exec` | Runs commands on the machine running Terraform (e.g. write the IP to a file) |

Uses an SSH `connection` block (user, private key, public IP). The next step in the story is CI/CD, with Jenkins picking up app changes via webhook and running Terraform.

---

### Day 6 · Workspaces
📁 [`Day6-Workspaces`](./Day6-Workspaces)

**What it's about:** one codebase, multiple environments (dev / stage / prod), each with its own isolated state.

**The problem:** applying different `.tfvars` files against one state file doesn't create new infrastructure. Terraform just *modifies* the existing resource.

**The solution:** workspaces keep a separate state per environment, stored under `terraform.tfstate.d/<env>/`.

```bash
terraform workspace new dev        # create
terraform workspace select dev     # switch
terraform workspace show           # where am I?
```

**Making config environment-aware** with a `map` variable and `lookup()`:
```hcl
instance_type = lookup(var.instance_type, terraform.workspace, "t2.micro")
# dev → t2.micro | stage → t2.medium | prod → t2.xlarge
```

---

### Day 7 · Secrets Management with HashiCorp Vault
📁 [`Day7-Vaults`](./Day7-Vaults)

**What it's about:** keeping passwords, tokens and keys out of `.tf` files and Git.

- Installing and running **Vault** on an EC2 instance (dev server)
- Vault UI: **Secret Engines** (KV, Kubernetes, etc.), **Access**, **Policies**
- Storing a key-value secret under the **KV** engine
- **AppRole authentication** (Vault's equivalent of an IAM role): policy → role → `role_id` + `secret_id`
- Terraform's **`vault` provider**: `resource` to create, **`data`** to read
- Reading a Vault secret and injecting it into an EC2 tag at apply time

```hcl
data "vault_kv_secret_v2" "example" {
  mount = "kv"
  name  = "test-secret"
}

# usage: data.vault_kv_secret_v2.example.data["username"]
```

> ⚠️ Vault IDs can change. In real projects, never commit `role_id` / `secret_id`; pass them through environment variables or a CI secret store.

---

### 🧱 Registry Modules
📁 [`Modules`](./Modules)

**What it's about:** don't reinvent the wheel. Use production-ready, community-tested modules from the Terraform Registry (`terraform-aws-modules`).

| Module | What it gives you |
|--------|-------------------|
| `vpc/aws` | VPC, public/private subnets, route tables, NAT & internet gateways |
| `ec2-instance/aws` | EC2 with security groups, key pairs, volumes, `user_data` |
| `s3-bucket/aws` | Buckets with versioning, encryption, logging, policies, static hosting |
| `lambda/aws` | Lambda functions for event-driven workloads, microservices, automation |
| `eks/aws` | EKS control plane, managed node groups, IAM roles, optional Fargate profiles |

Each folder file (`vpc.tf`, `ec2.tf`, `s3.tf`, `lambda.tf`, `eks.tf`) shows a working example and the key parameters and outputs, such as `vpc_id`, `public_subnets` and `public_ip`.

---

### 🧩 Quick-Reference Snippets (Resources)
📁 [`Resources`](./Resources)

Short, focused examples of individual Terraform concepts, handy for revision:

| File | Concept |
|------|---------|
| `variables.tf` | Input variables and outputs |
| `locals/` | `locals` for reusable, module-scoped values |
| `conditionals.tf` | Ternary expressions (`var.is_prod ? "t3.large" : "t2.micro"`) |
| `dependency.yml` | Implicit dependencies vs. explicit `depends_on` |
| `provisioners.tf` | `local-exec`, `remote-exec`, `file` |
| `lifecycleBlock.tf` | `create_before_destroy`, `ignore_changes`, `prevent_destroy` |
| `providerVersioning.tf` | Pinning providers with `required_providers` |
| `statefile_backend.tf` | S3 backend with encryption and DynamoDB locking |
| `module/` | A custom VPC module (`main.tf`, `variables.tf`, `outputs.tf`) |
| `s3_main.tf` | A simple S3 bucket with tags |

---

### 🎯 Interview Prep
📄 [`InterviewQuestions.md`](./InterviewQuestions.md) · 📄 [`Terraform Interview.pdf`](./Terraform%20Interview.pdf)

Concise answers to commonly asked Terraform questions, including:

- Features of Terraform and what `plan` / `apply` do
- Providers, multi-region and multi-cloud setups
- Implicit vs. explicit dependencies
- State file: what it is, why it matters, how to secure it
- Modules, variables, `locals`, loops (`count`, `for_each`, `for`)
- Importing existing resources (`terraform import`)
- Provisioners, lifecycle blocks, conditional expressions
- Local vs. remote backends, S3 + DynamoDB
- Handling secrets, provider versioning and module versioning
- `terraform state` commands (`list`, `show`, `mv`), `refresh`, `validate`, `fmt`
- Debugging with `TF_LOG` and `terraform console`
- Managing multiple environments with workspaces

---

## ⌨️ Terraform Command Cheat Sheet

| Command | Purpose |
|---------|---------|
| `terraform init` | Initialise the working directory, download providers, configure the backend |
| `terraform validate` | Check syntax and configuration without creating anything |
| `terraform fmt` | Auto-format `.tf` files |
| `terraform plan` | Preview changes (a dry run) |
| `terraform apply` | Create or update infrastructure |
| `terraform apply -var-file=prod.tfvars` | Apply with a specific variables file |
| `terraform destroy` | Tear down everything Terraform manages |
| `terraform show` | Show the current state |
| `terraform output` | Print output values |
| `terraform refresh` | Sync state with real infrastructure |
| `terraform import <type>.<name> <id>` | Bring existing resources under Terraform management |
| `terraform state list / show / mv` | Inspect and manipulate state |
| `terraform workspace new / select / show` | Manage workspaces |
| `terraform console` | Interactively evaluate expressions |
| `export TF_LOG=DEBUG` | Enable verbose logging |

---

## 🚀 Getting Started

**Prerequisites**
- An AWS account and an IAM user with programmatic access
- [Terraform](https://developer.hashicorp.com/terraform/install) installed
- [AWS CLI](https://aws.amazon.com/cli/) installed and configured
- *(Optional)* **GitHub Codespaces**, which is how I ran everything (Day 1 shows the dev container setup)

**Run any example**

```bash
# 1. Clone the repo
git clone https://github.com/Shubham0315/Terraform.git
cd Terraform

# 2. Pick a topic
cd Day1-Basics

# 3. Authenticate with AWS
aws configure

# 4. Run the workflow
terraform init
terraform plan
terraform apply

# 5. Clean up to avoid charges!
terraform destroy
```

> ⚠️ **Heads up:** AMI IDs, subnet IDs, bucket names and key pairs in the examples are specific to my account and region. Replace them with your own before running. Always `terraform destroy` when you're done.

---

## ✅ Best Practices Highlighted

- **Never hardcode** values: use variables, `tfvars` and `locals`
- **Split files** by purpose: `main.tf`, `variables.tf`, `outputs.tf`, `provider.tf`
- **Use modules** for anything reused; don't build a Terraform monolith
- **Use a remote backend** (S3 + DynamoDB) with encryption and locking, and never keep state in Git
- **Keep secrets out of code:** use Vault, AWS Secrets Manager or environment variables
- **Pin provider and module versions** for predictable deployments
- **Run `plan` before every `apply`**, and run `fmt` and `validate` regularly
- **One workspace per environment**, with no copy-pasted folders
- **Use `lifecycle` rules** (`prevent_destroy`, `create_before_destroy`) to protect critical resources

---

## 🛠️ Tech Stack

`Terraform` · `HCL` · `AWS (EC2, VPC, S3, DynamoDB, Lambda, EKS)` · `HashiCorp Vault` · `GitHub Codespaces` · `Python / Flask` (demo app)

---

## 👤 Author

**Shubham**
📌 GitHub: [@Shubham0315](https://github.com/Shubham0315)

If this repo helped you, consider giving it a ⭐. Feedback and suggestions are always welcome!
