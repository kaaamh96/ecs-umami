


#target group

resource "aws_lb_target_group" "umami_tg" {
  name        = "umami-tg"
  target_type = "ip"
  port        = var.app_port
  protocol    = "HTTP"
  vpc_id      = aws_vpc.umami_vpc.id


  health_check {
    path = "/health"
  }

}


#Application load balancer

resource "aws_lb" "umami_alb" {

  name               = "umami-alb"
  load_balancer_type = "application"
  security_groups    = [aws_security_group.umami_alb_sg.id]
  subnets            = [aws_subnet.umami_public_1a.id, aws_subnet.umami_public_1b.id]



}


#alb listener

resource "aws_lb_listener" "umami_listener" {
  load_balancer_arn = aws_lb.umami_alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
  type = "redirect"

  redirect {
    port        = "443"
    protocol    = "HTTPS"
    status_code = "HTTP_301"
  }
}

}


#alb listener for https 

resource "aws_lb_listener" "umami_https_listener" {
  load_balancer_arn = aws_lb.umami_alb.arn
  port              = 443
  protocol          = "HTTPS"

ssl_policy = "ELBSecurityPolicy-2016-08"
certificate_arn = aws_acm_certificate_validation.umami_cert_validation.certificate_arn

default_action {
  type = "forward"
  target_group_arn = aws_lb_target_group.umami_tg.arn
}
}