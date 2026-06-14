output "db_endpoint" {
  value = aws_db_instance.rp.endpoint
}


output "acm_certificate_arn" {
  value = data.aws_acm_certificate.main.arn
}

output "alb_dns_name" {
  value = aws_lb.rp.dns_name
}