resource "aws_cloudwatch_log_group" "umami_log_group" {
  name              = "/ecs/umami"
  retention_in_days = 7

  tags = {
    Name = "umami-logs"
  }
}