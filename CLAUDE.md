# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Rules

- **Never run commands outside the workspace** `/mnt/Dati4/Workspace/TerraformExamples`: no reading, writing or executing anything in other paths (the only exception is the session scratchpad provided by Claude Code for temporary files).
- **Cloud commands only after explicit confirmation**: before running `terraform init` (with the backend), `terraform plan`, `apply`, `destroy`, `import`, `state`, `output`, `force-unlock`, or `aws`, `az`, `kubectl`, `docker` (and any other tool that acts on a cloud account or on real infrastructure), show the exact command, say what it does (and whether it costs money or changes resources) and wait for the user's confirmation. **Each command needs its own confirmation**: a previous "yes" does not cover the next one. The same applies to the repo's shell scripts that call real cloud APIs, e.g. `tag.sh`, `push_image.sh` (23-ECR-PathsGames), `build_push.sh` (23), `tag_alb_network.sh` (20, 21, 22, 24, 24-ECS-Fargate-PathsGames, 28), `scansione.sh` (36), `traffico.sh` (35), `deploy*.sh` (Azure examples). Several of these run **inside `terraform apply`** through `terraform_data` + `local-exec` (image build/push in 23 and 23-ECR-PathsGames, ALB ENI tagging, `aws codepipeline start-pipeline-execution` in 28), so an apply needs the AWS CLI (and Docker for the two 23 folders) on the machine.
  - **Exceptions**, which may be run without asking because they do not touch any account: `terraform fmt` (also `-check`), `terraform validate` and `terraform test` with `mock_provider`.
  - `terraform init -backend=false` only downloads the providers and modules. It may be run, but tell the user the first time you run it.
  - The backends (S3 `alnao-dev-terraform`, Azure `alnaoterraformstorage`) need real credentials: **never** run `terraform init` with the backend without confirmation.
- **Never run git commands**, read-only ones included (`git status`, `git diff`, `git log`, ...). To know what changed, read the files; commits are made by the user.
- Never edit `.terraform/`, `.terraform.lock.hcl`, `*.tfstate`, generated `lambda_*.zip`/`function_*.zip`, `tfplan`, or the local `terraform.tfvars` files. Those files are gitignored and may contain personal data (emails, IPs, subscription ids). Change `terraform.tfvars.example` instead.

## What this repo is

A collection of standalone, didactic Terraform examples, one per folder: `AWS-EsempioNN-Descrizione/`, `AZURE-EsempioNN-Descrizione/`, plus `DEVOPS-`, `DOCKER-` and `KUBERNETES-Esempio01-*`. There is no build system, CI or linter config at the root. "Building" means `fmt`/`validate`/`plan`/`apply` inside an example folder. Write documentation, comments and Terraform `description`s in **Italian**, matching the existing READMEs.

- **Numbering**: AWS examples 01-31 have the **same numbers and topics as the user's CloudFormation examples** (`AwsCloudFormationExamples`, e.g. 10 Lambda Authorizer, 14 Glue Crawler, 15 SQS, 16 SNS, 20 Load Balancer). Terraform-only examples start at 33 (32 is Qwen3Coder). A second example on the same topic is a **variant** with a suffix and the same number (`AWS-Esempio02-IstanzaEC2-module`, `AWS-Esempio23-ECR-PathsGames`, `AWS-Esempio24-ECS-Fargate-PathsGames`); variants use their own resource prefix (`alnao-dev-terraform-esempio23-pg`, `aws-esempio23-pg.*`) and `Project` tag (`Development.aws.terraform23-ECR-PathsGames`) so they never collide with the main example. On 2026-12-01 the old 10-21 were renumbered (old->new: 10->11, 11->12, 12->13, 13->15, 14->19, 15->21, 16->33, 17->34, 18->35, 19->36, 20->23-ECR-PathsGames, 21->24-ECS-Fargate-PathsGames): state keys, resource names and `Project` tags changed with them, so stacks deployed before that date are under the old state keys (`terraform init -migrate-state` copies the old state to the new key, then `apply` recreates the renamed resources).
- `NO_AZURE-*` folders are abandoned (gitignored by `*NO_AZURE*`): ignore them unless asked.
- `TODO.md` is a work plan for a pending refactor of the AWS examples (names `aws-tf-esXX-<servizio>`, `default_tags`, default VPC, `terraform test` with mock providers, runtime/AMI upgrades). It ported over the changes already made in the user's CDK examples. Its proposals are **not yet confirmed by the user**: read it before working on that refactor, but do not treat its conventions as the current ones.
- `ROADMAP.md` holds free-form ideas for future examples.

## Commands

Run them from inside an example folder. Everything except `fmt`, `validate`, `test` and `init -backend=false` requires confirmation (see Rules).

```bash
terraform init -backend=false      # providers only, no state
terraform fmt -check -recursive
terraform validate
terraform test                     # only tests that use mock_provider
terraform init                     # real backend: needs credentials
terraform plan / apply / destroy   # e.g. -var region=... ; values also from terraform.tfvars
```

Terraform 1.16 is installed. The AWS examples pin `hashicorp/aws ~> 5.0`. There are no `tests/` folders yet.

Offline checks, without network or credentials:
- `terraform init -backend=false -plugin-dir=../AWS-Esempio01-BucketS3/.terraform/providers` reuses providers already downloaded by other examples (`aws` in 01, `archive` in 05/13, `random` in 23-ECR-PathsGames, `tls` in 32, `azurerm`/`null` in AZURE-05); add one `-plugin-dir` per provider needed.
- `validate` does not evaluate conditionals or `for` expressions with real values: a plan with `mock_provider` does (`terraform test` with a temporary `*.tftest.hcl` that has `command = plan` and `override_data` for `aws_caller_identity`, `aws_subnets`, ...). Delete the temporary test folder and the zips produced by `archive_file` afterwards.

## Structure of an example

- **AWS**: `backend.tf` holds the S3 backend `alnao-dev-terraform` (region `eu-central-1`, key `EsempioNNNome/terraform.tfstate`). `main.tf` holds `required_providers`, `provider`, `locals { common_tags = ... }` and resources. Larger examples split resources by service into files (`iam.tf`, `lambda.tf`, `s3.tf`, `api_gateway.tf`, `api_gateway_cors.tf`, `dynamodb.tf`, `cloudwatch.tf`, `website.tf`, ...). `variables.tf` has a `variable "tags"` map with defaults, and `outputs.tf` exposes the outputs used by the README commands.
- **Lambda code** is either `.py` files next to the `.tf` files or in `lambda_functions/`/`lambda/`. It is zipped with `data "archive_file"`, and the output zips are gitignored. Web pages (`website/*.tpl`) are rendered with `templatefile` and uploaded with `aws_s3_object`.
- **Azure**: `backend.tf` uses `azurerm` (resource group `alnao-terraform-resource-group`, storage account `alnaoterraformstorage`, container `alnao-terraform-blob-container`, key `esempioNNnome.tfstate`). Resource groups are named `alnao-terraform-esempioXX`. `azurerm` v4 needs the subscription (`ARM_SUBSCRIPTION_ID` or `subscription_id` in `terraform.tfvars`). A stuck state lock is released with `az storage blob lease break` (see root README).
- `AWS-Esempio32-Qwen3Coder` runs a GPU instance (`g6e.xlarge`, about 2-2.5 $/hour): be extra careful about costs.

### Cross-example dependencies

- **24-ECS-Fargate-PathsGames depends on 23-ECR-PathsGames**: it reads the repository and image through `data "aws_ecr_repository"`/`data "aws_ecr_image"`, so its plan fails if the 23 variant is not deployed. The image version is set only there (`image_tag`).
- **36** instantiates the local module `modules/config_region` once per region (`config.tf`), each with its own aliased provider.
- **24 ECS depends on 23 ECR** in the same way (repository `alnao-dev-terraform-esempio23-persone`, tag `image_tag`): destroy 24 before 23.
- **02-module** uses the registry module `terraform-aws-modules/ec2-instance/aws`.
- **17** uses the folder of example **02 as a local module** (`source = "../AWS-Esempio02-IstanzaEC2"`, like the CloudFormation nested stack): changing variables or outputs of 02 can break 17 (the backend of 02 is ignored with a warning, its provider block receives the same region).
- **28** contains a copy of the 23 application in `app/` (with tests and `buildspec.yml`); `tag_alb_network.sh` is copied in 20, 21, 22, 24, 24-ECS-Fargate-PathsGames and 28: a fix to one copy should go to all of them. 20 started as a copy of 22 (ALB, ASG, user data).
- The README of each example states its prerequisites.

## Tagging convention (every resource)

Every taggable AWS/Azure resource carries the standard tags. The user insists on this: never create untagged resources.

```hcl
Name        = "aws-esempioXX.<servizio>"          # "azure-esempioXX.<servizio>" on Azure
Environment = "dev"
Project     = "Development.aws.terraformXX-Descrizione"   # "Development.azure...." on Azure; used by Cost Explorer, keep it stable
Owner       = "AlNao"
CostCenter  = "dev"
ManagedBy   = "Terraform"
```

- The defaults live in `variable "tags"` in `variables.tf`. `main.tf` builds `local.common_tags`, and resources use `tags = merge(local.common_tags, { Name = "aws-esempioXX.<servizio>" })`. `default_tags { tags = local.common_tags }` in the provider (examples 20, 21, 32) is a safety net, not a replacement for explicit tags.
- RDS instances/clusters set `copy_tags_to_snapshot = true` (final and automated snapshots inherit the tags). EC2 instances tag their volumes (`root_block_device { tags = ... }` or `volume_tags`).
- Prefer standalone `aws_iam_policy` (taggable) over inline policies. Tag `root_block_device`, LB listeners, SSM parameters, launch templates (`tag_specifications` for instance/volume/network-interface) and ASGs (`tag { propagate_at_launch }`). ECS uses `propagate_tags = "SERVICE"` and `enable_ecs_managed_tags`.
- **CloudWatch log groups must always be declared and tagged**: every Lambda has an `aws_cloudwatch_log_group` `/aws/lambda/<function_name>` with `retention_in_days = var.log_retention_days`, and the function `depends_on` it. Otherwise Lambda creates an untagged, never-expiring group that survives `destroy`. The same applies to other implicit log groups (Step Functions, API Gateway access logs, ECS `awslogs`, Glue). A leftover group with the same name makes the apply fail with "already exists": it must be deleted first (ask the user, see Rules).
- Resources AWS creates outside Terraform get no tags. One example is the EIPs/ENIs of a public ALB, which examples with a public ALB tag via `terraform_data` + `local-exec` `tag_alb_network.sh`. List such untaggable resources in the README.
- Verify tags with `tags_all` per resource in `terraform show -json` of a plan.

## Editing notes

- **No apostrophes in security group descriptions** (`aws_security_group.description` and rule descriptions; e.g. "dell'ALB"). EC2 rejects them, `validate`/`plan` don't catch it, and the apply fails midway leaving partial state. Comments and IAM descriptions are fine.
- Every example README must have a **costs section** ("Costi"). It lists the resources that cost money: hourly or fixed monthly costs (EC2, NAT gateway, ALB, RDS, EFS, ECS Fargate, API Management, ...), costs per use (requests, GB stored or transferred, Lambda invocations), free tier coverage, and an indicative total for leaving the example deployed one day/one month in `eu-central-1` (or the example's default region). Say that prices are indicative and when they were checked, and point out the resources that keep costing until `destroy` (or after it, e.g. snapshots, retained log groups). When a change adds or removes a paid resource, update the section.
- When a README command references a generated name, prefer giving the resource a fixed name via a variable or output, so the README commands stay valid.
- Keep each README's commands in sync with the code (variable names, outputs, resource names, state key).
- Every example README must have a complete **cleanup section** ("Pulizia"/"Cleanup"). It covers emptying the buckets/ECR repositories that `destroy` cannot remove, the files uploaded by the README commands, the resources created outside Terraform (log groups left by old deploys, RDS final snapshots, SSM parameters/secrets created by scripts or by hand) and, as last command, `aws resourcegroupstaggingapi get-resources --tag-filters Key=Project,Values=<Project tag>`. When a change adds such a resource, update the cleanup section too.
- **README ending**: every `README.md` ends with a `## Changelog` table (`| Data | Modifica |`, one row per change requested by the user, ISO dates), followed by the standard AlNao footer (`# &lt; AlNao /&gt;` ... License). **Never modify the footer**. If a README lacks it, copy it verbatim from the root `README.md`.
- When adding or substantially changing an example, update its row in the root `README.md` table ("Elenco degli esempi": description, services, last update).
