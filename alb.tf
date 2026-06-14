#Target Group
resource "aws_lb_target_group" "rp" {
  name        = "rp-targets"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = aws_vpc.rp.id
  target_type = "instance"

  health_check {
    enabled             = true
    protocol            = "HTTP"
    path                = "/health"
    healthy_threshold   = 2
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
    matcher             = "200"
  }

  tags = {
    Name    = "rp-targets"
    Project = "ResumePortal"
  }
}

#Register rp-server-1 in the target group on port 80
resource "aws_lb_target_group_attachment" "server1" {
  target_group_arn = aws_lb_target_group.rp.arn
  target_id        = aws_instance.server1.id
  port             = 80
}

#Application Load Balancer
resource "aws_lb" "rp" {
  name               = "rp-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = [aws_subnet.public1.id, aws_subnet.public2.id]

  tags = {
    Name    = "rp-alb"
    Project = "ResumePortal"
  }
}

#HTTP listener - redirect to HTTPS
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.rp.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"
    redirect {
      protocol    = "HTTPS"
      port        = "443"
      status_code = "HTTP_301"
    }
  }
}

#HTTPS listener - forward to target group
resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.rp.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = data.aws_acm_certificate.main.arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.rp.arn
  }
}

#Route 53 alias - api.mounam.site -> ALB
resource "aws_route53_record" "api" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = "api.mounam.site"
  type    = "A"

  alias {
    name                   = aws_lb.rp.dns_name
    zone_id                = aws_lb.rp.zone_id
    evaluate_target_health = true
  }
}