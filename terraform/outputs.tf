output "rds_endpoint" {
  description = "RDS PostgreSQL endpoint"
  value       = aws_db_instance.umami_db.endpoint
}



output "ecr_repository_url" {
  description = "ECR repository URL"
  value       = aws_ecr_repository.umami_ecr.repository_url
}



output "alb_dns_name" {

  description = "ALB DNS NAME"
  value       = aws_lb.umami_alb.dns_name
}