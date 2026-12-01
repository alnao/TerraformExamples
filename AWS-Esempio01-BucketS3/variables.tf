
variable "region" {
  description = "Regione AWS in cui creare le risorse"
  type        = string
  default     = "eu-central-1" # Francoforte
}

variable "bucket_name" {
  description = "Nome del bucket S3 (unico in tutto AWS)"
  type        = string
  default     = "alnao-dev-terraform-esempio01-buckets3"
}

variable "tags" {
  description = "Tag standard applicati a tutte le risorse (il Name viene sovrascritto su ogni risorsa)"
  type        = map(string)
  default = {
    Name        = "aws-esempio01.bucket"
    Environment = "dev"
    Project     = "Development.aws.terraform01-BucketS3"
    Owner       = "AlNao"
    CostCenter  = "dev"
    ManagedBy   = "Terraform"
  }
}
variable "versioning_enabled" {
  description = "Abilita il versioning sul bucket"
  type        = bool
  default     = true
}

variable "force_destroy" {
  description = "Permette il destroy del bucket anche se contiene oggetti (comprese le versioni)"
  type        = bool
  default     = false
}

variable "acl" {
  description = "ACL predefinita (non usata: il bucket resta privato con Object Ownership di default)"
  type        = string
  default     = "private"
}
