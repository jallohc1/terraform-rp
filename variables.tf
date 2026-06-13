variable "db_password" {
  description = "Master password for the RDS database"
  type        = string
  sensitive   = true
}

variable "ses_sender_email" {
  description = "Verified sender email for SES"
  type        = string
}

variable "ses_applicant_email" {
  description = "Second verified email for applicant testing"
  type        = string
}