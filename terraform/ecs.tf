resource "aws_ecs_cluster" "umami_cluster" {

  name = "umami-cluster"
}


resource "aws_ecs_task_definition" "umami" {
  family                   = "umami-task"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"

  cpu    = "1024"
  memory = "2048"

  execution_role_arn = aws_iam_role.ecs_task_execution_role.arn

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "ARM64"
  }



  container_definitions = jsonencode([{
    name  = "umami"
    image = "umami:latest"

    essential = true

    portMappings = [
      {
        containerPort = var.app_port
        protocol      = "tcp"
      }
    ]


    secrets = [
      {
        name      = "DATABASE_URL"
        valueFrom = aws_secretsmanager_secret.umami_database_url.arn
      },
      {
        name      = "APP_SECRET"
        valueFrom = aws_secretsmanager_secret.umami_app_secret.arn
      }
    ]


    logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"         = "/ecs/umami"
        "awslogs-region"        = var.aws_region
        "awslogs-stream-prefix" = "ecs"
      }
    }

  }])

}