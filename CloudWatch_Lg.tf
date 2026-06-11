#CloudWatch Log Group
resource "aws_cloudwatch_log_group" "flow_logs" {
  name              = "/rp/vpc/flow-logs"
  log_group_class   = "STANDARD"
  retention_in_days = 30

  tags = {
    Project = "ResumePortal"
  }
}

#IAM Role for Flow Logs
resource "aws_iam_role" "flow_logs" {
  name        = "rp-flow-logs-role"
  description = "Allows VPC Flow Logs to write to CloudWatch"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "vpc-flow-logs.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

#Inline Policy for Flow Logs Role
resource "aws_iam_role_policy" "flow_logs" {
  name = "rp-flow-logs-policy"
  role = aws_iam_role.flow_logs.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams"
        ]
        Resource = "${aws_cloudwatch_log_group.flow_logs.arn}:*"
      }
    ]
  })
}

#VPC Flow Log
resource "aws_flow_log" "rp" {
  vpc_id                   = aws_vpc.rp.id
  traffic_type             = "ALL"
  max_aggregation_interval = 60
  log_destination_type     = "cloud-watch-logs"
  log_destination          = aws_cloudwatch_log_group.flow_logs.arn
  iam_role_arn             = aws_iam_role.flow_logs.arn

  tags = {
    Name    = "rp-vpc-flow-logs"
    Project = "ResumePortal"
  }
}