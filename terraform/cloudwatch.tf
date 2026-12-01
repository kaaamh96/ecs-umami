resource "aws_cloudwatch_log_group" "umami_log_group" {
  name = "/ecs/umami"

  tags = {
    Name = "umami-logs"
  }
}