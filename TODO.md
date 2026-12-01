# TODO - Allineamento degli esempi Terraform AWS alle modifiche fatte negli esempi CDK

Questo file è scritto per **un'altra chat di Claude Code** che lavorerà in questo repository. Le stesse modifiche sono già state fatte negli esempi AWS CDK del repository `PythonExamples` (cartella `AWS/CDK`, 34 esempi). Qui sotto c'è tutto quello che serve, senza bisogno di leggere quel repository: si lavora solo dentro `/mnt/Dati4/Workspace/TerraformExamples`.

**Ambito**: gli esempi `AWS-EsempioNN-*` (22 cartelle, compresa `AWS-Esempio02-IstanzaEC2-module`). Gli esempi `AZURE-*`, `DEVOPS-*`, `DOCKER-*`, `KUBERNETES-*` e `NO_AZURE-*` **non** fanno parte del lavoro, salvo richiesta esplicita dell'utente. Il punto 7 (Changelog nei README) vale però per tutti i README.

Lingua: README, commenti e messaggi in italiano, come il resto del repository.


> **Nota (2026-12-01)**: gli esempi AWS sono stati rinumerati per allinearli agli esempi CloudFormation (vedi CLAUDE.md, "Numbering"). I numeri citati in questo file sono quelli vecchi: 10->11, 11->12, 12->13, 13->15, 14->19, 15->21, 16->33, 17->34, 18->35, 19->36, 20->23-ECR-PathsGames, 21->24-ECS-Fargate-PathsGames. Alcuni punti sono gia' stati fatti (log group dichiarati, MySQL 8.4, VPC di default nei nuovi esempi).

## 0. Regole di lavoro (questo repository non ha ancora un `CLAUDE.md`: crearlo per primo, vedi punto 8)

- **Mai comandi o file fuori da** `/mnt/Dati4/Workspace/TerraformExamples` (eccezione: la scratchpad della sessione).
- **Comandi cloud solo dopo conferma esplicita**, uno per uno: `terraform plan` e `terraform apply`/`destroy` con il provider vero, `aws`, `az`, `tag.sh`, … Prima di ogni comando mostrare il comando, cosa fa e se costa.
  - Senza chiedere si possono eseguire solo `terraform fmt`, `terraform validate` e `terraform test` con **mock provider**.
  - `terraform init -backend=false` scarica solo i provider, non tocca l'account. Va bene, ma va detto all'utente la prima volta.
  - Il backend S3 (`alnao-dev-terraform`) richiede le credenziali: **mai** `terraform init` con il backend senza conferma.
- **Mai comandi git**, nemmeno in lettura. I commit li fa l'utente.
- **Un esempio alla volta.** Si parte con un **pilota** di 3 esempi (consigliati 01, 05 e 11, il più complesso), si mostrano all'utente i risultati (nomi, tag, diff), e dopo la sua conferma si procede a gruppi (02-10, 12-21).
- Non toccare `.terraform/`, `*.tfstate`, `*.zip` generati e `terraform.tfvars` con dati personali.
- Dopo ogni esempio: `terraform fmt -check`, `terraform validate` e `terraform test` (punto 6). Alla fine un riepilogo all'utente: cosa è cambiato, cosa non è verificato con un apply vero, decisioni aperte.


## 1. Decisioni già prese dall'utente (per gli esempi CDK, da applicare anche qui)

1. **Nome di ogni risorsa** `aws-<strumento>-<numero>-<servizio>`, tutto minuscolo con i trattini. Il **tag `Name` è sempre uguale al nome della risorsa**. Nel CDK è `aws-py-cdkXX-<servizio>`.
   - **Proposta per questo repository: `aws-tf-esXX-<servizio>`** (es. `aws-tf-es05-hello`), con il prefisso in un `locals { prefix = "aws-tf-es05" }`. **Da confermare con l'utente prima di iniziare.**
2. **Bucket S3**: i nomi sono unici in tutto AWS, quindi alla fine c'è l'id dell'account: `"${local.prefix}-<servizio>-${data.aws_caller_identity.current.account_id}"`. L'account lo legge Terraform, **non deve essere una variabile impostata dall'utente**. Vanno tolte le variabili come `bucket_name`, e vanno sistemati i nomi derivati (`"${var.bucket_name}-logs"`, `"${var.table_name}-trigger-bucket"`).
3. **Ruoli IAM** (e instance profile): i nomi valgono per tutto l'account, quindi alla fine c'è la region: `"${local.prefix}-<servizio>-role-${data.aws_region.current.name}"` (attributo `name` nel provider AWS 5.x usato dal repository; nel 6.x diventa `region`).
4. **Ambito: tutto.** Ogni risorsa che accetta un nome ha il nome della convenzione, e ogni risorsa che accetta tag ha i tag standard con il suo `Name`.
5. **VPC e subnet di default**: gli esempi con una rete usano **per default la VPC di default della region e le sue subnet**, che restano modificabili come variabili (punto 4).
6. **README**: ogni `README.md` deve finire con due sezioni, `## Changelog` e il footer AlNao, che non va mai modificato. Nel Changelog si aggiunge una riga per ogni modifica chiesta dall'utente. Formato:
   ```
   ## Changelog
   | Data | Modifica |
   |------|----------|
   | 2026-11-17 | ... |
   ```
   Se un README non ha il footer, si aggiunge quello standard (copiarlo da un README esistente del repository).


## 2. Revisione generale: problemi trovati nella versione CDK, da cercare anche qui

**Trovati con grep in questo repository (novembre 2026):**
- **Runtime Lambda `python3.11`** in 17 punti: passare a `python3.13`, l'ultimo supportato, e valutare `architectures = ["arm64"]`, che costa circa il 20% in meno. Allineare anche `python_version`/`glue_version` (Glue `3.0` → `5.0`).
- **Amazon Linux 2** (fuori supporto dal 30/06/2026) in `AWS-Esempio14-WordpressEFS/main.tf` e `AWS-Esempio15-WordpressScaling/main.tf`: passare ad AL2023 (`data "aws_ssm_parameter"` su `/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64`, oppure `data "aws_ami"` con `al2023-ami-*`), e controllare gli script di user data (`yum` → `dnf`, pacchetti).
- **Key pair e SSH** (`key_name`, porta 22) in `Esempio02`, `02-module`, `14`, `15`, `18` (`ec2.tf`), `20` (`ec2.tf`): sostituirli con **Session Manager**. Il ruolo dell'istanza ha `AmazonSSMManagedInstanceCore`, non c'è la regola per la porta 22 né `key_name`.
- **IMDSv2** obbligatorio (`metadata_options { http_tokens = "required" }` su istanze e launch template): oggi c'è solo in 3 file.
- **Engine RDS `8.0`**: verificare che la versione MySQL sia ancora in supporto standard (nel CDK è `8.4`).

**Da verificare esempio per esempio** (nel CDK erano errori reali):
- **03 sito su S3**: una bucket policy che nega `aws:SecureTransport=false` blocca l'endpoint website, che è solo HTTP, e il sito risponde 403.
- **04 CloudFront**: usare Origin Access Control (`aws_cloudfront_origin_access_control`) al posto di Origin Access Identity, con il bucket privato.
- **05-07, Lambda e log group**: senza un `aws_cloudwatch_log_group` dichiarato, Lambda crea il log group da sola, senza tag e senza scadenza, e il gruppo resta dopo il destroy (punto 3).
- **06 EventBridge**: il bucket deve essere dello stack con le notifiche EventBridge attive (`aws_s3_bucket_notification` con `eventbridge = true`). Una regola su un bucket esterno non scatta.
- **08 API Gateway**: se ci sono stage e alias, l'integrazione deve usare la stage variable (`...:${stageVariables.lambdaAlias}/invocations`), con un permesso per alias e stage.
- **09 DynamoDB**: numeri con la virgola rifiutati da DynamoDB in scrittura, `Decimal` non serializzabile in lettura, nessun 400/404/409. Controllare il codice Lambda.
- **Log di API Gateway**: `logging_level`/`data_trace_enabled`/`access_log_settings` richiedono `aws_api_gateway_account` con il ruolo CloudWatch, un'impostazione unica per tutta la region che resta dopo il destroy. Valutare con l'utente.
- **11 Lambda Application S3 Utils**: nel CDK è stato rifatto con Aurora Serverless v2 a 0 ACU con Data API (Lambda fuori dalla VPC, niente endpoint di Secrets Manager, costo fisso da ~80-90 a ~1 $/mese) e con il bucket privato e gli URL prefirmati. Proporre all'utente le stesse scelte, senza applicarle senza conferma.
- **12 Glue**: versione 5.0, script caricato dal codice Terraform (`aws_s3_object`), log group del job dichiarato e passato con `--continuous-log-logGroup` (nome sotto `/aws-glue/jobs/`).
- **13 SQS/SNS**: nessun indirizzo email scritto nel codice (variabile facoltativa); dead-letter queue sulla coda.
- **14/15 WordPress**: nella VPC di default non ci sono subnet private con NAT, quindi le istanze non scaricano i pacchetti. Per default subnet pubbliche con IP pubblico, raggiungibili solo dal security group del load balancer, più una variabile per usare subnet private con NAT.
- **20/21 ECR/ECS**: se si crea una VPC con NAT gateway (~35 $/mese), valutare la VPC di default senza NAT.


## 3. Tag

Oggi il `Name` è per esempio (`aws-esempioXX.yy`) e i tag arrivano da `var.tags` in ogni `variables.tf`. Diventa:

| Tag | Valore |
|-----|--------|
| `Name` | **nome della risorsa**, `aws-tf-esXX-<servizio>` |
| `Environment` | `dev` |
| `Project` | `Development.aws.terraformXX-YY` (**invariato**: serve a Cost Explorer) |
| `Owner` | `AlNao` |
| `CostCenter` | `dev` |
| `ManagedBy` | `Terraform` (`Sh` per le risorse create da script o dalla CLI dei README) |

Come applicarli:
- **`default_tags` nel provider** per i cinque tag comuni (oggi c'è solo negli esempi 20 e 21):
  ```hcl
  provider "aws" {
    region = var.region
    default_tags { tags = local.standard_tags } # Environment, Project, Owner, CostCenter, ManagedBy
  }
  ```
  e su ogni risorsa solo `tags = { Name = "${local.prefix}-<servizio>" }`. Terraform unisce i due insiemi in `tags_all`.
- **Dove `default_tags` non basta**:
  - `aws_autoscaling_group` vuole blocchi `tag { key, value, propagate_at_launch }`: `propagate_at_launch = true` per i tag standard e `false` per `Name`, perché le istanze hanno il loro dal launch template;
  - `aws_launch_template` vuole `tag_specifications` per `instance`, `volume` **e** `network-interface`, con tutti i tag e il `Name` delle istanze;
  - un'istanza con IP pubblico assegnato all'avvio ha l'ENI creata da EC2: usare `volume_tags`/`root_block_device.tags`, e per l'ENI un launch template collegato oppure un `aws_network_interface` dichiarato (come per l'Elastic IP);
  - le tabelle DynamoDB con repliche hanno i tag anche sulla replica.
- **Lambda e log group**:
  - ogni Lambda, comprese quelle di supporto, ha un `aws_cloudwatch_log_group` (`/aws/lambda/<nome>`, `retention_in_days = 7`, tag) e `logging_config { log_format = "Text", log_group = aws_cloudwatch_log_group.x.name }`;
  - il suo ruolo **non** ha `AWSLambdaBasicExecutionRole` (che contiene `logs:CreateLogGroup` su tutto) ma una policy con solo `logs:CreateLogStream` e `logs:PutLogEvents` su `"${aws_cloudwatch_log_group.x.arn}:*"`.

  Il motivo: durante il destroy le ultime righe di log arrivano dopo la cancellazione del gruppo, e con `CreateLogGroup` Lambda lo ricrea senza tag.
- **Stesso discorso per gli altri log group impliciti**: EKS, CodeBuild, Step Functions, ECS `awslogs`, Glue.
- **Non taggabili**: le ENI gestite dai servizi (NAT, load balancer, RDS, EFS, Fargate) e gli IP pubblici assegnati all'avvio. Va scritto nei README.


## 4. VPC e subnet di default

In Terraform è semplice e non serve nessuno script:
```hcl
variable "vpc_id" {
  type    = string
  default = null # null = VPC di default della region
}
variable "subnet_ids" {
  type    = list(string)
  default = null # null = due subnet della VPC di default, in zone diverse
}

data "aws_vpc" "default" { default = true }
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
  filter {
    name   = "default-for-az"
    values = ["true"]
  }
}
locals {
  vpc_id     = coalesce(var.vpc_id, data.aws_vpc.default.id)
  subnet_ids = var.subnet_ids != null ? var.subnet_ids : slice(sort(data.aws_subnets.default.ids), 0, 2)
}
```
- I `data` leggono l'account solo al plan: nei test si sostituiscono con `override_data` (punto 6).
- Mai zone di disponibilità scritte nel codice: si derivano dalle subnet (`data "aws_subnet"`) o da `data "aws_availability_zones"`.
- Le subnet "private" per default sono le stesse subnet pubbliche della VPC di default (vedi 14/15 al punto 2).
- Nei README: come passare una VPC diversa (`-var vpc_id=... -var 'subnet_ids=[...]'`) e che succede se la region non ha più la VPC di default (`aws ec2 create-default-vpc`).


## 5. Convenzione dei nomi: come applicarla in Terraform

- In ogni esempio:
  ```hcl
  data "aws_caller_identity" "current" {}
  data "aws_region" "current" {}
  locals {
    prefix = "aws-tf-es05" # aws-tf-esXX
    # nomi con suffisso: bucket (unici in tutto AWS) e ruoli IAM (validi in tutto l'account)
    account = data.aws_caller_identity.current.account_id
    region  = data.aws_region.current.name
  }
  resource "aws_lambda_function" "hello" {
    function_name = "${local.prefix}-hello"
    tags          = { Name = "${local.prefix}-hello" }
    ...
  }
  ```
- Le variabili con nomi impostati dall'utente (`bucket_name`, `lambda_function_name`, `table_name`, `instance_name`, …) vanno tolte o diventano solo la parte `<servizio>`, con il prefisso aggiunto dal codice.
- **Eccezioni** (le stesse del CDK):

  | Risorsa | Nome |
  |---------|------|
  | Bucket S3 | `"${local.prefix}-<servizio>-${local.account}"` (massimo 63 caratteri, minuscolo) |
  | Ruoli IAM, instance profile | `"${local.prefix}-<servizio>-role-${local.region}"` (ruoli massimo 64 caratteri) |
  | Log group | percorso del servizio + nome: `/aws/lambda/aws-tf-esXX-<funzione>`, `/aws-glue/jobs/…`, `/aws/vendedlogs/states/…`, `/ecs/…`, `/aws/eks/<cluster>/cluster` |
  | Database del Glue Data Catalog, data source AppSync | `aws_tf_esXX_<servizio>` (solo lettere, numeri e `_`) |
  | Capacity provider ECS | `cp-aws-tf-esXX-<servizio>` (il nome non può iniziare con `aws`) |
  | Parametri SSM | non possono iniziare con `aws` o `ssm` |
  | Load balancer, target group | massimo 32 caratteri |
  | Risorse senza nome (EC2, Elastic IP, ENI, EFS, VPC, CloudFront, stage API, …) | solo il tag `Name` `aws-tf-esXX-<servizio>` |

- **Riferimenti per nome**: usare sempre gli attributi delle risorse (`aws_glue_connection.x.name`, `aws_appsync_datasource.x.name`, …) invece di ripetere la stringa.
- **Stato remoto**: le `key` del backend (`Esempio05Lambda/terraform.tfstate`) possono restare uguali. Se l'utente vuole uniformarle, cambiarle significa uno stato nuovo: prima il destroy con lo stato vecchio.
- **Effetti dei nomi fissi** (da scrivere nei README): un solo deploy per account e region. Le modifiche che richiedono la sostituzione di una risorsa con nome fisso possono fallire o richiedere `create_before_destroy = false` / destroy e apply.


## 6. Verifica senza cloud: `terraform test` con mock provider

Terraform 1.16 è installato e supporta `mock_provider`. Per ogni esempio aggiungere `tests/naming.tftest.hcl`:
```hcl
mock_provider "aws" {
  override_data {
    target = data.aws_caller_identity.current
    values = { account_id = "123456789012" }
  }
  override_data {
    target = data.aws_region.current
    values = { name = "eu-central-1" }
  }
  # VPC e subnet di default finte (solo negli esempi con rete)
  override_data {
    target = data.aws_vpc.default
    values = { id = "vpc-12345678", cidr_block = "172.31.0.0/16" }
  }
}

run "nomi_e_tag" {
  command = plan
  assert {
    condition     = aws_lambda_function.hello.function_name == "aws-tf-es05-hello"
    error_message = "nome della Lambda fuori convenzione"
  }
  assert {
    condition     = aws_lambda_function.hello.tags["Name"] == aws_lambda_function.hello.function_name
    error_message = "tag Name diverso dal nome"
  }
}
```
- Comandi senza cloud: `terraform init -backend=false` (scarica i provider), `terraform fmt -check`, `terraform validate`, `terraform test`.
- In più, uno **script di controllo** generale da creare una volta in una cartella di supporto chiesta all'utente (es. `tools/check_plan.py`):
  - legge `terraform show -json` di un piano fatto con il mock provider, oppure analizza i `.tf` con `python-hcl2`;
  - controlla per ogni risorsa: nome con prefisso `aws-tf-esXX-`, minuscolo, lunghezza massima, account sui bucket, region sui ruoli;
  - controlla che `tags_all` contenga i 6 tag con `Name` uguale al nome, che ogni Lambda abbia un `logging_config` verso un log group dichiarato, e che nessun ruolo abbia `AWSLambdaBasicExecutionRole` o `logs:CreateLogGroup`.

  L'obiettivo è nessun problema per ogni esempio.
- Un elenco "prima → dopo" dei nomi, da mostrare all'utente dopo il pilota.

Nessun `terraform plan`/`apply` con il provider vero senza conferma esplicita dell'utente per ogni comando.


## 7. Documentazione

- Ogni README di esempio AWS:
  - nomi delle risorse aggiornati nei comandi;
  - paragrafo sui tag con il `Name` per risorsa;
  - sezione VPC (come cambiarla);
  - sezione di pulizia completa: `terraform destroy`, file caricati a mano, log group lasciati da deploy vecchi, verifica finale con `aws resourcegroupstaggingapi get-resources --tag-filters Key=Project,Values=<Project>`;
  - riga nel `## Changelog`.
- Tutti i README del repository (anche Azure e gli altri) devono avere `## Changelog` prima del footer (punto 1.6).
- `README.md` principale: aggiornare "Tag standard applicati alle risorse" (`Name` per risorsa, `default_tags`), aggiungere una sezione **Convenzione dei nomi** (punto 5 con la tabella delle eccezioni) e l'elenco degli esempi AWS con 1-3 frasi ciascuno.
- `ROADMAP.md`: una voce per il lavoro fatto.


## 8. `CLAUDE.md` da creare (primo passo)

Il repository non ha un `CLAUDE.md`. Crearlo, in inglese come quello degli altri repository dell'utente, con:
- le regole del punto 0: workspace, comandi cloud con conferma, comandi permessi senza conferma, niente git;
- la regola dei README: Changelog + footer;
- la struttura del repository: una cartella per esempio, `main.tf`/`variables.tf`/`outputs.tf`/`backend.tf`, backend S3 `alnao-dev-terraform`, esempi Azure con backend `alnaoterraformstorage`;
- la convenzione dei tag e dei nomi (punti 3 e 5) e i test (punto 6).


## 9. Ordine consigliato

1. Creare `CLAUDE.md` (punto 8) e chiedere all'utente le decisioni aperte:
   - prefisso `aws-tf-esXX` (punto 1);
   - `default_tags` sì/no (consigliato sì);
   - log di API Gateway (punto 2);
   - riprogettazione dell'11 (punto 2);
   - chiavi del backend (punto 5).
2. Script di controllo e test (punto 6), poi pilota su 01, 05 e 11. Mostrare nomi e diff, poi aspettare la conferma.
3. Esempi AWS a gruppi: 02-10, 12-21. Per ognuno revisione (punto 2), tag (punto 3), VPC (punto 4), nomi (punto 5), test (punto 6), README (punto 7).
4. Changelog in tutti i README, README principale, `ROADMAP.md`, riepilogo finale all'utente con quanto non verificato da un apply reale.


## Changelog
| Data | Modifica |
|------|----------|
| 2026-11-17 | Prima versione: elenco delle modifiche da riportare dagli esempi CDK del repository PythonExamples |
