# Terraform Examples
  <p align="center">
   <img src="https://img.shields.io/badge/Terraform-623CE4?logo=terraform&logoColor=white"   height=32/>
   <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white"    height=32/>
   <img src="https://img.shields.io/badge/Azure-0078D4?logo=microsoftazure&logoColor=white"   height=32/>
  </p>

**Terraform** è uno strumento open source per l'Infrastructure as Code (IaC) che consente di definire, gestire e versionare infrastrutture cloud tramite file di configurazione testuali. Supporta numerosi provider, tra cui AWS, Azure, Google Cloud e molti altri.

Questo repository raccoglie una collezione di esempi pratici per l'utilizzo di Terraform su diversi provider cloud, principalmente AWS e Azure. Ogni cartella contiene un esempio autonomo, pensato per mostrare best practice, modularità e parametrizzazione.
Ogni esempio è contenuto in una cartella specifica e include:
  - File di configurazione Terraform (`main.tf`, `variables.tf`, `outputs.tf`, ecc. )
  - Un file README.md con istruzioni specifiche
  - Eventuali moduli riutilizzabili


**Prerequisiti** necessari al funzionamento degli esempi:
- [Terraform](https://www.terraform.io/downloads.html) installato, consigliato anche Docker
- Account cloud attivo e funzionante (AWS, Azure, ecc.), 
   - ⚠️ Nota importante: l'esecuzione di questi esempi nel cloud potrebbe causare costi indesiderati ⚠️
- Per ogni cloud attivo, è necessario avere le credenziali configurate:
   - Per **AWS** devono essere configurate le credenziali tramite il comando `aws configure` della AWS CLI
      - Nota: lo stato remoto di tutti gli esempi vengono salvati nel bucket `alnao-dev-terraform`, modificare il file `backend.ft` per personalizzare questa configurazione.
   - Per **Azure** devono essere configurate le credenziali tramite il comando `az login` della Azure CLI
      - In ambiente di sviluppo/laboratorio si può configurare la subscription di default con la procedura:
         - Eseguire la login da cli `az login`
         - Recuperare la lista delle subscription `az account list --output table`
         - Configurare la subscription di default con il nome o con l'id, per esempio:
            ```
            `az account set --subscription "xxxx-xxxx-xxxx-xxxx-xxxx"`
            ```
         - Oppure creare file `terraform.tfvars` con il contenuto
            ```
            subscription_id = "xxxx-xxxx-xxxx-xxxx-xxxx"
            ```
         - La *nuova* versione del *provider terraform azure* necessita **sempre** la subscription configurata: in `azurerm-v4' bisogna specificare esplicitamente la subscription oppure tramite la variabile d'ambiente ARM_SUBSCRIPTION_ID.
            ```bash
            export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
            ```
      - Per alcuni termplate (Esempio08) necessita pacchetti specifici:
         ```sudo npm install -g azure-functions-core-tools@4 --unsafe-perm true```
      - Nota: lo stato remoto degli esempi viene salvato nello storage-container `alnaoterraformstorage`, modificare il file `backend.tf` per personalizzare questa configurazione.
         - In caso di blocco (per interruzione improvvisa di precedenti comandi `apply`) con errore `Error: Error acquiring the state lock` si deve procedere manualmente allo sblocco con il comando:
            ```
            az storage blob lease break \
            --account-name alnaoterraformstorage \
            --container-name alnao-terraform-blob-container \
            --blob-name esempio04frontdoor.tfstate
            ```
            oppure da console web selezionando il file `esempioXX.tfstate` e usando la funzionalità "Break lease" (se disponibile)
        
      

## Tag standard applicati alle risorse

Tutti gli esempi AWS e Azure usano un set comune di tag per uniformare la governance delle risorse e semplificare la fatturazione, la ricerca e il monitoring.

Tag applicati:
- `Name`: nome della singola risorsa nel formato `aws-esempioXX.<risorsa>` o `azure-esempioXX.<risorsa>` (diverso per ogni risorsa)
- `Environment`: `dev`
- `Project`: `Development.aws.terraformXX-YY` o `Development.azure.terraformXX-YY`
- `Owner`: `AlNao`
- `CostCenter`: `dev`
- `ManagedBy`: `Terraform`

Esempio di mapping:
```hcl
Name        = "aws-esempio02.ec2"
Environment = "dev"
Project     = "Development.aws.terraform02-IstanzaEC2"
Owner       = "AlNao"
CostCenter  = "dev"
ManagedBy   = "Terraform"
```

I tag comuni sono definiti nella variabile `tags` di ogni `variables.tf`; ogni risorsa li riceve con `tags = merge(local.common_tags, { Name = "aws-esempioXX.<risorsa>" })`, cosi' il `Name` identifica la singola risorsa. Ogni README di esempio ha una sezione **Tag** con le risorse che non accettano tag, una sezione **Costi** e una sezione **Pulizia** che termina con la verifica:
```bash
aws resourcegroupstaggingapi get-resources --region eu-central-1 --tag-filters Key=Project,Values=Development.aws.terraformXX-YY
```

## Elenco degli esempi

⚠️ **Nota importante**: l'esecuzione di questi esempi nel cloud potrebbe causare costi indesiderati ⚠️

**Note sullo stato remoto:**
- **AWS**: lo stato remoto viene salvato nel bucket `alnao-dev-terraform`, modificare il file `backend.tf` per personalizzare.
- **Azure**: lo stato remoto viene salvato nello storage-container `alnaoterraformstorage` del `alnao-terraform-resource-group`, modificare il file `backend.tf` per personalizzare. In tutti gli esempi Azure, i Resource Group creati hanno nome `alnao-terraform-esempioXX`.

| Cloud | Esempio | Dettagli |
|:---:|---|---|
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [BucketS3](AWS-Esempio01-BucketS3/) | Crea un bucket S3 su region di Francoforte (eu-central-1), tagging e alcune opzioni configurabili <br> **Servizi**: S3 <br> Ultimo aggiornamento con test completo: Aprile 2026 |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [IstanzaEC2](AWS-Esempio02-IstanzaEC2/) | Crea un'istanza EC2 con Amazon Linux 2023, Security Group configurabile per SSH/HTTP/HTTPS, supporto chiavi SSH, volumi EBS cifrati, user data per inizializzazione e Elastic IP opzionale <br> **Servizi**: EC2, VPC, EBS, IAM <br> Ultimo aggiornamento con test completo: Aprile 2026 |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [IstanzaEC2-module](AWS-Esempio02-IstanzaEC2-module/) | Crea una istanza EC2 usando il modulo ufficiale disponibile su `registry.terraform.io/modules/terraform-aws-modules/ec2-instance/aws` <br> **Servizi**: EC2 (modulo ufficiale Terraform) <br> Ultimo aggiornamento con test completo: Aprile 2026 |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [WebSiteS3](AWS-Esempio03-WebSiteS3/) | Hosting di sito web statico su S3 con configurazione automatica di accesso pubblico, CORS, versioning, custom error pages e upload automatico di file HTML <br> **Servizi**: S3 (Static Website Hosting) <br> Ultimo aggiornamento con test completo: Aprile 2026 |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [CloudFront](AWS-Esempio04-CloudFront/) | Distribuzione CloudFront CDN con origine S3 privata, Origin Access Control (OAC), cache policy (TTL, query string, header, compressione gzip/brotli) con una seconda policy per `/static/*`, custom error responses, WAF opzionale e domini personalizzati con certificati ACM <br> **Servizi**: CloudFront, S3, ACM, WAF <br> Ultimo aggiornamento: Dicembre 2026 (modifiche non ancora testate con apply) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [Lambda](AWS-Esempio05-Lambda/) | Lambda function Python 3.11 che lista oggetti in bucket S3 con parametro path, Function URL per invocazione HTTP diretta, CORS configurato, supporto VPC, Dead Letter Queue opzionale e CloudWatch Alarms <br> **Servizi**: Lambda, S3, IAM, CloudWatch <br> Ultimo aggiornamento con test completo: Aprile 2026 |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [EventBridge](AWS-Esempio06-EventBridge/) | Regole EventBridge sugli eventi S3 (creazione e cancellazione) che invocano una Lambda, con pattern matching, input transformer, retry, DLQ e allarmi, piu' una regola schedulata (cron) con una Lambda che pulisce gli oggetti vecchi del bucket <br> **Servizi**: EventBridge, Lambda, S3, SQS, CloudWatch <br> Ultimo aggiornamento: Dicembre 2026 (modifiche non ancora testate con apply) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [StepFunction](AWS-Esempio07-StepFunction/) | Step Function che sposta i file dal bucket A al bucket B (copia e cancellazione del sorgente) e invoca una Lambda di log, avviata da EventBridge solo per i file che corrispondono a un pattern (`input/*`), con catch, retry e X-Ray opzionale <br> **Servizi**: Step Functions, Lambda, S3, EventBridge, CloudWatch <br> Ultimo aggiornamento: Dicembre 2026 (modifiche non ancora testate con apply) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [ApiGateway](AWS-Esempio08-ApiGateway/) | API Gateway REST con due metodi - GET /files (lista file da S3) e POST /calculate (calcola ipotenusa dati cateti), integrazione Lambda proxy, CORS, Usage Plan con rate limiting, API Key opzionale <br> **Servizi**: API Gateway, Lambda, S3, CloudWatch <br> Ultimo aggiornamento con test completo: Aprile 2026 |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [DynamoDB](AWS-Esempio09-DynamoDB/) | Tabella DynamoDB con billing flessibile, indici GSI/LSI, Streams, Point-in-Time Recovery, autoscaling, TTL e Global Tables, Lambda che carica i file da S3 e API CRUD (HTTP API + Lambda) per leggere, creare, modificare e cancellare gli elementi <br> **Servizi**: DynamoDB, Lambda, API Gateway HTTP, S3, EventBridge, CloudWatch <br> Ultimo aggiornamento: Dicembre 2026 (modifiche non ancora testate con apply) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [LambdaAuthorizer](AWS-Esempio10-LambdaAuthorizer) | REST API protetta da un Lambda Authorizer TOKEN: login con password su SSM che restituisce un JWT HS256 (senza librerie esterne), CRUD dei film su DynamoDB, import di un CSV da S3 con EventBridge <br> **Servizi**: API Gateway REST, Lambda, DynamoDB, S3, EventBridge, SSM <br> Ultimo aggiornamento: Dicembre 2026 (non ancora testato con apply) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [RDS](AWS-Esempio11-RDS/) | Cluster Aurora MySQL (di default Serverless v2 con pausa automatica) e istanza RDS MySQL 8.4 autonoma, password generate da RDS in Secrets Manager, accesso pubblico configurabile, backup, CloudWatch Logs, parameter group, Enhanced Monitoring e Performance Insights opzionali <br> **Servizi**: RDS Aurora Serverless v2, RDS MySQL, Secrets Manager, CloudWatch <br> Ultimo aggiornamento: Dicembre 2026 (modifiche non ancora testate con apply) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [Lambda Appl](AWS-Esempio12-LambdaApplicationS3Utils/) | Applicazione serverless completa per gestire l'intero ciclo di vita dei file: caricamento, import su database, export e reportistica; Aurora a capacita' fissa oppure Serverless v2 con pausa automatica <br> **Servizi**: Lambda, S3, DynamoDB, RDS, API Gateway, EventBridge, Secrets Manager, SSM, CloudWatch, IAM <br> Ultimo aggiornamento: Dicembre 2026 (modifiche non ancora testate con apply) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [Glue job](AWS-Esempio13-GlueJob) | Applicazione serverless che carica un excel, esegue un Job-ETL nel csv eseguendo un filtro sui dati<br> **Servizi**: Glue job, Step function, Lambda, S3, EventBridge <br> Ultimo aggiornamento con test completo: Giugno 2026 |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [GlueCrawlerRDS](AWS-Esempio14-GlueCrawlerRDS) | Glue Crawler con classifier CSV `;` che cataloga i file S3 nel Data Catalog, job Glue 5.0 che li scrive su RDS MySQL con una connessione JDBC, workflow crawler-job avviato da una Step Function (integrazione SDK) all'arrivo del file, endpoint VPC per il job <br> **Servizi**: Glue, RDS, Step Functions, EventBridge, S3, VPC Endpoint <br> Ultimo aggiornamento: Dicembre 2026 (non ancora testato con apply) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [SQS](AWS-Esempio15-SQS/) | Coda SQS con dead-letter queue: producer e consumer dietro una HTTP API (lettura a richiesta, come l'esempio CloudFormation) oppure worker invocato dalla coda con event source mapping e partial batch response <br> **Servizi**: SQS, Lambda, API Gateway HTTP, CloudWatch <br> Ultimo aggiornamento: Dicembre 2026 (modifiche non ancora testate con apply) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [SNS](AWS-Esempio16-SNS) | Topic SNS con fan-out su due code SQS (una con filter policy sulle priorita' alte) con DLQ e Lambda consumer, email facoltativa e Step Function che pubblica sul topic <br> **Servizi**: SNS, SQS, Lambda, Step Functions <br> Ultimo aggiornamento: Dicembre 2026 (non ancora testato con apply) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [ElasticIP](AWS-Esempio17-ElasticIP) | Elastic IP con associazione separata su un'istanza EC2 creata riusando l'esempio 02 come modulo Terraform <br> **Servizi**: EC2, Elastic IP <br> Ultimo aggiornamento: Dicembre 2026 (non ancora testato con apply) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [EFS](AWS-Esempio18-EFS) | File system EFS cifrato montato da piu' istanze in zone diverse con TLS, IAM e access point, file system policy e lifecycle verso Infrequent Access <br> **Servizi**: EFS, EC2, IAM, Session Manager <br> Ultimo aggiornamento: Dicembre 2026 (non ancora testato con apply) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [Wordpress](AWS-Esempio19-WordpressEFS) | Un ambiente minimale su AWS che esegue un sito WordPress <br> **Servizi**: EC2, EFS, RDS senza Balancer e senza scaling <br> Ultimo aggiornamento con test completo: Luglio 2026 |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [LoadBalancer](AWS-Esempio20-LoadBalancer) | Application Load Balancer davanti a un gruppo fisso di istanze: regole del listener (path verso un secondo target group, risposta fissa, redirect), health check e sticky session <br> **Servizi**: ALB, EC2, Auto Scaling <br> Ultimo aggiornamento: Dicembre 2026 (non ancora testato con apply) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [Scaling](AWS-Esempio21-WordpressScaling) | Una piattaforma WordPress scalabile su AWS con Scaling Automatico. Due lambda per *giocare* con lo scaling <br> **Servizi**: ALB, ASG, RDS, EFS, EC2, Lambda <br> Ultimo aggiornamento con test completo: Agosto 2026 |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [CloudWatchAlarm](AWS-Esempio22-CloudWatchAlarm) | Auto Scaling group di istanze Apache dietro un ALB governato da allarmi CloudWatch: step scaling (allarmi CPU definiti nel template) oppure target tracking, allarmi dell'ALB (5xx, istanze non sane, latenza p90) su SNS, composite alarm e dashboard, con stress test tramite Run Command <br> **Servizi**: ASG, ALB, CloudWatch Alarms, SNS, SSM Run Command <br> Ultimo aggiornamento: Dicembre 2026 (non ancora testato con apply) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [ECR](AWS-Esempio23-ECR) | Repository ECR con un'immagine (API Persone in Python) costruita da Terraform da un Dockerfile locale, scan on push, lifecycle policy e replica facoltativa in un'altra regione <br> **Servizi**: ECR, Docker <br> Ultimo aggiornamento: Dicembre 2026 (non ancora testato con apply) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [ECR PathsGames](AWS-Esempio23-ECR-PathsGames) | Variante dell'esempio 23: repository ECR privato in cui Terraform copia l'immagine pubblica `pathsgames/pathsgames` di Docker Hub (scan on push e lifecycle policy), eseguita poi su un'istanza EC2 con Docker insieme a un container PostgreSQL. Segreti generati e salvati su SSM Parameter Store, log dei container su CloudWatch <br> **Servizi**: ECR, EC2, SSM Parameter Store, CloudWatch Logs, IAM <br> Ultimo aggiornamento: Novembre 2026 (rinumerato da 20 a Dicembre 2026) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [ECS](AWS-Esempio24-ECS) | L'immagine dell'esempio 23 su ECS con istanze EC2: capacity provider con managed scaling, rete bridge con porte dinamiche dietro ALB, posizionamento spread/binpack e service auto scaling sulla CPU <br> **Servizi**: ECS su EC2, Capacity provider, ASG, ALB, Application Auto Scaling, CloudWatch Logs <br> Ultimo aggiornamento: Dicembre 2026 (non ancora testato con apply) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [ECS Fargate PathsGames](AWS-Esempio24-ECS-Fargate-PathsGames) | Variante dell'esempio 24: l'immagine Paths Games della variante 23-ECR-PathsGames su ECS Fargate dietro un Application Load Balancer, con PostgreSQL come container sidecar nel task, segreti SSM iniettati dalla task definition, health check, circuit breaker e propagazione dei tag ai task <br> **Servizi**: ECS Fargate, ECR, ALB, SSM Parameter Store, CloudWatch Logs, IAM <br> Ultimo aggiornamento: Novembre 2026 (rinumerato da 21 a Dicembre 2026) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [VpcEndpoint](AWS-Esempio25-VpcEndpoint) | VPC dedicata con subnet private senza NAT: endpoint gateway S3 e DynamoDB con endpoint policy, endpoint di interfaccia per Session Manager, bucket raggiungibile solo dall'endpoint, flow logs e Client VPN facoltativo con certificati generati da Terraform <br> **Servizi**: VPC, VPC Endpoint, Client VPN, ACM, S3, DynamoDB, Session Manager <br> Ultimo aggiornamento: Dicembre 2026 (non ancora testato con apply) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [BlockchainLambda](AWS-Esempio26-BlockchainLambda) | Blockchain didattica con proof of work: sei Lambda Python per transazioni, mining, saldi, catena e verifica, tabelle DynamoDB, HTTP API con CORS e pagina Bootstrap su S3 <br> **Servizi**: Lambda, DynamoDB, API Gateway HTTP, S3 <br> Ultimo aggiornamento: Dicembre 2026 (non ancora testato con apply) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [EKS](AWS-Esempio27-EKS) | Cluster EKS con access entry e node group gestito (launch template taggato), log del control plane, metrics-server, RDS MySQL 8.4 e manifest Kubernetes generato con microservizio Spring Boot, NLB e HPA <br> **Servizi**: EKS, EC2, RDS, NLB, SSM Parameter Store <br> Ultimo aggiornamento: Dicembre 2026 (non ancora testato con apply) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [CodePipelineCICD](AWS-Esempio28-CodePipelineCICD) | Pipeline CI/CD: sorgente S3 (o GitHub con CodeConnections), CodeBuild con test, docker build e push su ECR, deploy automatico su ECS Fargate dietro ALB <br> **Servizi**: CodePipeline, CodeBuild, ECR, ECS Fargate, ALB, S3 <br> Ultimo aggiornamento: Dicembre 2026 (non ancora testato con apply) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [GraphQL](AWS-Esempio29-GraphQL) | Lista note con API GraphQL su AppSync: resolver JavaScript su DynamoDB (lettura, inserimento, modifica, cancellazione), API key, log su CloudWatch e pagina Bootstrap su S3 <br> **Servizi**: AppSync, DynamoDB, S3 <br> Ultimo aggiornamento: Dicembre 2026 (non ancora testato con apply) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [WebSocket](AWS-Esempio30-WebSocket) | Gioco multigiocatore "indovina il numero": HTTP API per le azioni, WebSocket API per le notifiche in tempo reale, undici Lambda, cinque tabelle DynamoDB con TTL, API di amministrazione con token e pagine su S3 <br> **Servizi**: API Gateway WebSocket e HTTP, Lambda, DynamoDB, EventBridge, S3 <br> Ultimo aggiornamento: Dicembre 2026 (non ancora testato con apply) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [ElasticBeanstalk](AWS-Esempio31-ElasticBeanstalk) | Paths Games su Elastic Beanstalk (Docker su Amazon Linux 2023) con un bundle Docker Compose (applicazione + PostgreSQL) generato da Terraform, LoadBalanced o SingleInstance <br> **Servizi**: Elastic Beanstalk, EC2, ALB, S3 <br> Ultimo aggiornamento: Dicembre 2026 (non ancora testato con apply) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [Qwen3Coder](AWS-Esempio32-Qwen3Coder) | Istanza EC2 g6e.xlarge con GPU NVIDIA L40S (48 GB) e Deep Learning AMI che esegue Qwen3-Coder-30B-A3B-Instruct in FP8 con vLLM: API compatibile OpenAI raggiungibile solo con il port forwarding di Session Manager, log su CloudWatch, spot opzionale. ⚠️ Istanza GPU: circa 2-2,5 $/ora <br> **Servizi**: EC2 (GPU), IAM, SSM, CloudWatch Logs <br> Ultimo aggiornamento: Dicembre 2026 (non ancora testato con apply) |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [Rekognition](AWS-Esempio33-RekognitionImageDetector) | Applicazione serverless che analizza le immagini caricate su S3 con Amazon Rekognition, salva gli elementi riconosciuti su DynamoDB e marca le immagini che contengono una parola chiave parametrica. Include API REST e due pagine web Bootstrap per upload e consultazione <br> **Servizi**: Rekognition, S3, Lambda, DynamoDB, API Gateway, CloudWatch <br> Ultimo aggiornamento con test completo: Agosto 2026 |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [Textract](AWS-Esempio34-Textract) | Applicazione serverless che analizza le immagini caricate su S3 con Amazon Textract e ne estrae testo secondo schema libero o regole, salva gli elementi su un json con il risutato dell'analisi. Include API REST e sito web per upload e consultazione. <br> **Servizi**: Textract, S3, Lambda, API Gateway, CloudFront<br> Ultimo aggiornamento con test completo: Agosto 2026 |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [CloudWatchAlarmSNS](AWS-Esempio35-CloudWatchAlarmSNS) | Un sito Apache su EC2 con url che rispondono 200, 401 e 403: i log in formato JSON vanno su CloudWatch, i metric filter li trasformano in metriche e tre allarmi diversi (soglia, percentuale di errore, anomaly detection) notificano un topic SNS. Il topic manda la mail e invoca una Lambda che salva lo storico su DynamoDB, consultabile da una pagina web tramite API Gateway. Inclusi dashboard, query Logs Insights e uno script di generazione traffico <br> **Servizi**: EC2, CloudWatch Logs, CloudWatch Alarms, SNS, Lambda, DynamoDB, API Gateway, IAM, SSM <br> Ultimo aggiornamento con test completo: Settembre 2026 |
| <img src="https://img.shields.io/badge/AWS-%23FF9900?logo=AmazonAWS&logoColor=white" height=24/> | 📁 [ConfigTagScanner](AWS-Esempio36-ConfigTagScanner) | Verifica con AWS Config, la sua regola nativa REQUIRED_TAGS e una regola custom in CloudFormation Guard per i tipi non coperti, quali risorse dell'account non hanno i tag obbligatori (`project`, `cost`, `environment`, `createdWith`, `createdBy`) in piu' regioni (Oregon, Irlanda, Francoforte, Ohio, N. Virginia) riunite da un configuration aggregator, notifica le non conformi su SNS tramite EventBridge con inoltro cross-region e include un cruscotto web Bootstrap con il dettaglio dei tag mancanti per regione e uno script di scansione da CLI <br> **Servizi**: AWS Config (recorder, managed rule, Guard custom policy rule, aggregator), S3, SNS, EventBridge, Lambda, API Gateway, IAM <br> Ultimo aggiornamento con test completo: Settembre 2026 (versione multi-regione non ancora testata con apply) |
| <img src="https://img.shields.io/badge/Azure-0078D4?logo=microsoftazure&logoColor=white" height=24/> | 📁 [Storage](AZURE-Esempio01-Storage/) | Crea un Azure Storage Account con container blob (equivalente ad AWS S3), con configurazioni avanzate per sicurezza, versioning, soft delete, lifecycle management e replica geografica <br> **Servizi**: Storage Account, Blob Container <br> Ultimo aggiornamento: Febbraio 2026 |
| <img src="https://img.shields.io/badge/Azure-0078D4?logo=microsoftazure&logoColor=white" height=24/> | 📁 [IstanzeVM](AZURE-Esempio02-IstanzeVM/) | Crea una Virtual Machine Linux (Ubuntu 22.04) con Virtual Network, Public IP opzionale, Network Security Group, autenticazione SSH o password, boot diagnostics, managed disk opzionale e cloud-init <br> **Servizi**: Virtual Machine, VNet, NSG, Public IP <br> Ultimo aggiornamento: Febbraio 2026 |
| <img src="https://img.shields.io/badge/Azure-0078D4?logo=microsoftazure&logoColor=white" height=24/> | 📁 [WebsiteBlob](AZURE-Esempio03-WebsiteBlob/) | Hosting di sito web statico su Blob Storage con HTTPS nativo, CORS configurato, versioning, soft delete, Azure CDN opzionale per performance e supporto domini personalizzati con certificati gestiti <br> **Servizi**: Blob Storage, CDN <br> Ultimo aggiornamento: Febbraio 2026 |
| <img src="https://img.shields.io/badge/Azure-0078D4?logo=microsoftazure&logoColor=white" height=24/> | 📁 [FrontDoor](AZURE-Esempio04-FrontDoor/) | Distribuzione Azure Front Door (Standard/Premium) con origine Blob Storage, HTTPS automatico, Anycast routing, Rules Engine per caching, WAF integrato opzionale, health probes, DDoS protection e certificati SSL gestiti <br> **Servizi**: Front Door, Blob Storage, WAF <br> Ultimo aggiornamento: Febbraio 2026 |
| <img src="https://img.shields.io/badge/Azure-0078D4?logo=microsoftazure&logoColor=white" height=24/> | 📁 [Functions](AZURE-Esempio05-Functions/) | Azure Function Python 3.11 che lista blob in Storage Container con parametro path, HTTP Trigger per invocazione REST, Managed Identity per accesso storage, Application Insights per monitoring <br> **Servizi**: Functions, Storage Account, Application Insights <br> Ultimo aggiornamento: Febbraio 2026 |
| <img src="https://img.shields.io/badge/Azure-0078D4?logo=microsoftazure&logoColor=white" height=24/> | 📁 [EventGrid](AZURE-Esempio06-EventGrid/) | Event Grid System Topic su Storage Account che triggera Function quando blob viene creato, Event Grid Subscription con filtri avanzati, batching configurabile, retry policy e Dead Letter destination opzionale <br> **Servizi**: Event Grid, Functions, Storage Account, Application Insights <br> Ultimo aggiornamento: Marzo 2026 |
| <img src="https://img.shields.io/badge/Azure-0078D4?logo=microsoftazure&logoColor=white" height=24/> | 📁 [LogicApps](AZURE-Esempio07-LogicApps/) | Logic App Workflow che copia blob da storage A a B e invoca Function per logging, trigger automatico quando blob viene aggiunto, API Connection per Blob Storage, Managed Identity per accesso sicuro <br> **Servizi**: Logic Apps, Functions, Blob Storage, Managed Identity <br> Ultimo aggiornamento: Marzo 2026 |
| <img src="https://img.shields.io/badge/Azure-0078D4?logo=microsoftazure&logoColor=white" height=24/> | 📁 [APIManagement](AZURE-Esempio08-APIManagement/) | API Management (Consumption SKU) con due API - GET /api/files (lista blob) e POST /api/calculate (calcola ipotenusa), backend Azure Functions, policies personalizzate, Application Insights logger <br> **Servizi**: API Management, Functions, Application Insights <br> ⚠️ *In fase di revisione* — Ultimo aggiornamento: Febbraio 2026 |
| <img src="https://img.shields.io/badge/Azure-0078D4?logo=microsoftazure&logoColor=white" height=24/> | 📁 [CosmosMongo](AZURE-Esempio09-CosmosMongo/) | Database CosmosDB con API MongoDB, consistency levels configurabili, geo-replication multi-region, autoscaling, modalità serverless, backup periodic/continuous, free tier e Analytical Storage per Synapse Link <br> **Servizi**: CosmosDB (MongoDB API) <br> ⚠️ *In fase di revisione* — Ultimo aggiornamento: Gennaio 2026 |
| <img src="https://img.shields.io/badge/DevOps-0A0A0A?logo=devdotto&logoColor=white" height=24/> | 📁 [Pipeline](DEVOPS-Esempio01-Pipeline/) | Pipeline CI/CD di esempio <br> **Servizi**: Pipeline <br> ⚠️ *In fase di revisione* — Ultimo aggiornamento: Ottobre 2025 |
| <img src="https://img.shields.io/badge/Docker-2496ED?logo=docker&logoColor=white" height=24/> | 📁 [Nginx](DOCKER-Esempio01-Nginx/) | Crea un container Docker *locale* con server Nginx che serve una pagina HTML personalizzata con Bootstrap 5, mappando la porta 8001 e montando una directory locale per i file web <br> **Servizi**: Docker, Nginx <br> Ultimo aggiornamento: Ottobre 2025 |
| <img src="https://img.shields.io/badge/Kubernetes-326CE5?logo=kubernetes&logoColor=white" height=24/> | 📁 [Nginx](KUBERNETES-Esempio01-Nginx/) | Crea un deployment Kubernetes *locale* con server Nginx che serve una pagina HTML personalizzata con Bootstrap 5, usando ConfigMap per i file web, Service con NodePort e supporto per scaling automatico <br> **Servizi**: Kubernetes, Nginx, ConfigMap, Service <br> Ultimo aggiornamento: Ottobre 2025 |


## Comandi principali
1. Inizializza la cartella di lavoro:
   ```bash
   terraform init
   ```
2. Visualizza il piano di esecuzione:
   ```bash
   terraform plan
   ```
3. Applica la configurazione:
   ```bash
   terraform apply
   ```
4. Distruggi le risorse:
   ```bash
   terraform destroy
   ```


## Risorse utili
- [AlNao Debian HandBook](https://github.com/alnao/alnao/blob/main/DEBIAN.md) per una guida di installazione di Docker e Terraform in sistemi GNU Linux Debian
- [Documentazione Terraform](https://www.terraform.io/docs)
- [Provider AWS](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Provider Azure](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)


## Changelog
| Data | Modifica |
|------|----------|
| 2026-12-01 | Tag `Name` per singola risorsa, sezioni Tag/Costi/Pulizia in ogni README, aggiunto l'esempio 32 Qwen3Coder |
| 2026-12-01 | Aggiunti gli esempi AWS dal 22 al 31 (dagli esempi CloudFormation corrispondenti) e aggiornata la riga dell'esempio 32 rivisto |
| 2026-12-01 | Numerazione degli esempi AWS allineata agli esempi CloudFormation: spostati 10-21 (vecchi 16-19 ora 33-36, ECR ed ECS con Paths Games diventati varianti di 23 e 24), nuovi esempi 10, 14, 16, 17, 18 e 20, correzioni a 04, 06, 07, 09, 11, 12 e 15 |


# &lt; AlNao /&gt;
Tutti i codici sorgente e le informazioni presenti in questo repository sono frutto di un attento e paziente lavoro di sviluppo da parte di AlNao, che si è impegnato a verificarne la correttezza nella massima misura possibile. Qualora parte del codice o dei contenuti sia stato tratto da fonti esterne, la relativa provenienza viene sempre citata, nel rispetto della trasparenza e della proprietà intellettuale. 


Alcuni contenuti e porzioni di codice presenti in questo repository sono stati realizzati anche grazie al supporto di strumenti di intelligenza artificiale, il cui contributo ha permesso di arricchire e velocizzare la produzione del materiale. Ogni informazione e frammento di codice è stato comunque attentamente verificato e validato, con l’obiettivo di garantire la massima qualità e affidabilità dei contenuti offerti. 


Per ulteriori dettagli, approfondimenti o richieste di chiarimento, si invita a consultare il sito [AlNao.it](https://www.alnao.it/).


## License
Made with ❤️ by <a href="https://www.alnao.it">AlNao</a>
&bull; 
Public projects 
<a href="https://www.gnu.org/licenses/gpl-3.0"  valign="middle"> <img src="https://img.shields.io/badge/License-GPL%20v3-blue?style=plastic" alt="GPL v3" valign="middle" /></a>
*Free Software!*


Il software è distribuito secondo i termini della GNU General Public License v3.0. L'uso, la modifica e la ridistribuzione sono consentiti, a condizione che ogni copia o lavoro derivato sia rilasciato con la stessa licenza. Il contenuto è fornito "così com'è", senza alcuna garanzia, esplicita o implicita.


The software is distributed under the terms of the GNU General Public License v3.0. Use, modification, and redistribution are permitted, provided that any copy or derivative work is released under the same license. The content is provided "as is", without any warranty, express or implied.



