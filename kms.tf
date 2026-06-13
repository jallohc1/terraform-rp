#Caller identity for key policy
#data "aws_caller_identity" "current" {}

#KMS Key - S3
resource "aws_kms_key" "s3" {
  description              = "Encrypts resumes in the S3 bucket - PII data"
  key_usage                = "ENCRYPT_DECRYPT"
  customer_master_key_spec = "SYMMETRIC_DEFAULT"
  enable_key_rotation      = true

   deletion_window_in_days  = 7

  policy = jsonencode({
    Version = "2012-10-17"
   Statement = [
      {
        Sid    = "EnableRootAndAdmin"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::975050154381:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "AllowEC2RoleUseOfKey"
        Effect = "Allow"
        Principal = {
          AWS = aws_iam_role.ec2.arn
        }
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey"
        ]
        Resource = "*"
      }
    ] 
  })

  tags = {
    Project = "ResumePortal"
  }
}

resource "aws_kms_alias" "s3" {
  name          = "alias/rp-s3-key"
  target_key_id = aws_kms_key.s3.key_id
}

#KMS Key - RDS
resource "aws_kms_key" "rds" {
  description              = "Encrypts the RDS PostgreSQL database"
  key_usage                = "ENCRYPT_DECRYPT"
  customer_master_key_spec = "SYMMETRIC_DEFAULT"
  enable_key_rotation      = true

  deletion_window_in_days = 7

  policy = jsonencode({
    Version = "2012-10-17"
 Statement = [
      {
        Sid    = "EnableRootAndAdmin"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::975050154381:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "AllowEC2RoleUseOfKey"
        Effect = "Allow"
        Principal = {
          AWS = aws_iam_role.ec2.arn
        }
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey"
        ]
        Resource = "*"
      }
    ]
  })

  tags = {
    Project = "ResumePortal"
  }
}

resource "aws_kms_alias" "rds" {
  name          = "alias/rp-rds-key"
  target_key_id = aws_kms_key.rds.key_id
}