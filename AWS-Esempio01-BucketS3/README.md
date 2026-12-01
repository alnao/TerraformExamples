# AWS-Esempio01-BucketS3

Questo modulo Terraform crea un bucket S3 parametrico su AWS, con region di default Francoforte (eu-central-1), salvataggio dello stato remoto su S3, tagging e molte opzioni configurabili.
- ⚠️ Nota importante: l'esecuzione di questi esempi nel cloud potrebbe causare costi indesiderati ⚠️

**Variabili principali**
- `region`: Regione AWS (default: eu-central-1)
- `bucket_name`: Nome del bucket S3
- `tags`: Mappa di tag da applicare
- `versioning_enabled`: Abilita versioning (default: true)
- `force_destroy`: Cancella bucket anche se non vuoto

**Tag**
Il bucket ha i tag standard del repository (`Environment`, `Project`, `Owner`, `CostCenter`, `ManagedBy`) definiti nella variabile `tags`, con `Name = aws-esempio01.bucket`. La configurazione del versioning non e' una risorsa taggabile.

**Comandi principali**
1. Inizializza la cartella:
   ```bash
   terraform init
   ```
2. Visualizza il piano di esecuzione:
   ```bash
   terraform plan
   ```
3. Applica la configurazione:
   ```bash
   terraform apply -var 'bucket_name=alnao-dev-terraform-esempio01-buckets3'
   ```

**Note**
- Lo stato remoto viene salvato nel bucket `alnao-dev-terraform` con chiave `Esempio01bucketS3/terraform.tfstate`.
- Modifica le variabili nel file `variables.tf` o tramite CLI/TFVARS per personalizzare il comportamento.
- Il nome del bucket e' unico in tutto AWS: se `alnao-dev-terraform-esempio01-buckets3` e' gia' usato, passa un altro nome con `-var bucket_name=...` (anche nei comandi di pulizia).


## Costi
Prezzi indicativi del listino AWS per `eu-central-1` (dicembre 2026), da verificare su [calculator.aws](https://calculator.aws/):
- **Bucket vuoto**: nessun costo, S3 non ha costi fissi.
- **Storage S3 Standard**: circa 0,0245 $ per GB al mese. Con il versioning attivo si pagano anche le versioni precedenti degli oggetti sovrascritti o cancellati.
- **Richieste**: circa 0,0054 $ ogni 1.000 PUT/LIST e 0,00043 $ ogni 1.000 GET.
- **Free tier** (solo nei primi 12 mesi dell'account): 5 GB di storage, 2.000 PUT e 20.000 GET al mese.

Per i pochi file di prova di questo esempio il costo e' praticamente nullo (meno di 0,01 $ al mese). Il costo resta finche' gli oggetti e le loro versioni restano nel bucket.


## Pulizia
Con `force_destroy = false` (default) il `destroy` fallisce se il bucket contiene oggetti o versioni. Il modo piu' semplice per svuotarlo, comprese le versioni, e' attivare `force_destroy` prima del destroy:
```bash
terraform apply -var force_destroy=true
terraform destroy -var force_destroy=true
```
Verifica finale che non sia rimasta nessuna risorsa dell'esempio:
```bash
aws resourcegroupstaggingapi get-resources --region eu-central-1 \
  --tag-filters Key=Project,Values=Development.aws.terraform01-BucketS3
```


## Changelog
| Data | Modifica |
|------|----------|
| 2026-12-01 | Tag `Name` per risorsa, descrizioni delle variabili in italiano, sezioni Costi e Pulizia con verifica finale dei tag, rimosso l'esempio d'uso come modulo (percorso e tag non validi) |


# &lt; AlNao /&gt;
Tutti i codici sorgente e le informazioni presenti in questo repository sono frutto di un attento e paziente lavoro di sviluppo da parte di AlNao, che si è impegnato a verificarne la correttezza nella misura massima possibile. Qualora parte del codice o dei contenuti sia stato tratto da fonti esterne, la relativa provenienza viene sempre citata, nel rispetto della trasparenza e della proprietà intellettuale. 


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



