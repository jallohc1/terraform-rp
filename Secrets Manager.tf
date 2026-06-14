#Secrets Manager - DB Credentials
resource "aws_secretsmanager_secret" "db" {
  name        = "rp/db-credentials"
  description = "PostgreSQL credentials for resume portal"

  tags = {
    Project = "ResumePortal"
  }
}

resource "aws_secretsmanager_secret_version" "db" {
  secret_id = aws_secretsmanager_secret.db.id
  secret_string = jsonencode({
    engine   = "postgres"
    host     = aws_db_instance.rp.address
    username = "portaladmin"
    password = var.db_password
    port     = 5432
    dbname   = "portal"
  })
  
   lifecycle {
    ignore_changes = [secret_string]
  }
}

#Security Group for rotation Lambda
resource "aws_security_group" "rotation_lambda" {
  name        = "rp-rotation-lambda-sg"
  description = "Allow rotation Lambda to reach RDS and Secrets Manager"
  vpc_id      = aws_vpc.rp.id

  tags = {
    Name    = "rp-rotation-lambda-sg"
    Project = "ResumePortal"
  }
}

resource "aws_vpc_security_group_egress_rule" "rotation_lambda_all" {
  security_group_id = aws_security_group.rotation_lambda.id
  description       = "All outbound"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

#Allow rotation Lambda to reach RDS on 5432
resource "aws_vpc_security_group_ingress_rule" "rds_from_rotation" {
  security_group_id            = aws_security_group.rds.id
  description                  = "PostgreSQL from rotation Lambda"
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
  referenced_security_group_id = aws_security_group.rotation_lambda.id
}

#IAM role for rotation Lambda
resource "aws_iam_role" "rotation_lambda" {
  name = "rp-secret-rotation-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Project = "ResumePortal"
  }
}

#VPC access for the Lambda (ENI management)
resource "aws_iam_role_policy_attachment" "rotation_lambda_vpc" {
  role       = aws_iam_role.rotation_lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
}

#Rotation permissions
resource "aws_iam_role_policy" "rotation_lambda" {
  name = "rp-secret-rotation-policy"
  role = aws_iam_role.rotation_lambda.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:DescribeSecret",
          "secretsmanager:GetSecretValue",
          "secretsmanager:PutSecretValue",
          "secretsmanager:UpdateSecretVersionStage"
        ]
        Resource = aws_secretsmanager_secret.db.arn
      },
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetRandomPassword"
        ]
        Resource = "*"
      }
    ]
  })
}

#Rotation Lambda (AWS serverless application repo template)
resource "aws_serverlessapplicationrepository_cloudformation_stack" "rotation" {
  name           = "rp-secret-rotation"
  application_id = "arn:aws:serverlessrepo:us-east-1:297356227824:applications/SecretsManagerRDSPostgreSQLRotationSingleUser"

  capabilities = [
    "CAPABILITY_IAM",
    "CAPABILITY_RESOURCE_POLICY",
  ]

  parameters = {
    functionName        = "rp-secret-rotation"
    endpoint            = "https://secretsmanager.us-east-1.amazonaws.com"
    vpcSubnetIds        = "${aws_subnet.private1.id},${aws_subnet.private2.id}"
    vpcSecurityGroupIds = aws_security_group.rotation_lambda.id
  }
}

#Allow Secrets Manager to invoke the rotation function
resource "aws_lambda_permission" "rotation" {
  statement_id  = "AllowSecretsManagerInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_serverlessapplicationrepository_cloudformation_stack.rotation.outputs.RotationLambdaARN
  principal     = "secretsmanager.amazonaws.com"
}

#Attach rotation schedule to the secret
resource "aws_secretsmanager_secret_rotation" "db" {
  secret_id           = aws_secretsmanager_secret.db.id
  rotation_lambda_arn = aws_serverlessapplicationrepository_cloudformation_stack.rotation.outputs.RotationLambdaARN

  rotation_rules {
    automatically_after_days = 30
  }
}

#SES - Verify sender email
resource "aws_ses_email_identity" "sender" {
  email = var.ses_sender_email
}

#SES - Verify second email (applicant testing)
resource "aws_ses_email_identity" "applicant" {
  email = var.ses_applicant_email
}