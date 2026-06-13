#IAM Role for EC2
resource "aws_iam_role" "ec2" {
  name        = "rp-ec2-role"
  description = "Allows EC2 to access S3, Secrets Manager, SES, and Session Manager"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Project = "ResumePortal"
  }
}

#SSM managed policy (Session Manager access)
resource "aws_iam_role_policy_attachment" "ec2_ssm" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

#Custom least-privilege inline policy
resource "aws_iam_role_policy" "ec2" {
  name = "rp-ec2-policy"
  role = aws_iam_role.ec2.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowS3UploadResumes"
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetObject"
        ]
        Resource = "${aws_s3_bucket.resumes.arn}/*"
      },
      {
        Sid    = "AllowReadSecret"
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue"
        ]
        Resource = "arn:aws:secretsmanager:us-east-1:975050154381:secret:rp/*"
      },
      {
        Sid    = "AllowKMSForS3AndRDS"
        Effect = "Allow"
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey"
        ]
        Resource = [
          aws_kms_key.s3.arn,
          aws_kms_key.rds.arn
        ]
      },
      {
        Sid    = "AllowSendEmail"
        Effect = "Allow"
        Action = [
          "ses:SendEmail",
          "ses:SendRawEmail"
        ]
        Resource = "*"
      },
      {
        Sid    = "AllowCloudWatchLogs"
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams",
          "logs:CreateLogGroup"
        ]
        Resource = "arn:aws:logs:us-east-1:975050154381:log-group:/rp/*"
      }
    ]
  })
}

#Instance profile (required to attach the role to EC2)
resource "aws_iam_instance_profile" "ec2" {
  name = "rp-ec2-profile"
  role = aws_iam_role.ec2.name
}