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
    image = "${aws_ecr_repository.umami_ecr.repository_url}:latest"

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



#ECSSERVICE

resource "aws_ecs_service" "umami_service" {

  count = var.deploy_ecs_service ? 1 : 0

  name            = "umami-service"
  cluster         = aws_ecs_cluster.umami_cluster.id
  task_definition = aws_ecs_task_definition.umami.arn
  desired_count   = 1
  launch_type     = "FARGATE"



  load_balancer {
    target_group_arn = aws_lb_target_group.umami_tg.arn
    container_name   = "umami" #from task definition container name
    container_port   = var.app_port
  }



  network_configuration {

    subnets          = [aws_subnet.umami_private_1a.id, aws_subnet.umami_private_1b.id]
    security_groups  = [aws_security_group.umami_ecs_sg.id]
    assign_public_ip = false
  }

  #we want these things running before ECS service is running so ECS service will wait for them to be created first 
  depends_on = [
    aws_lb_listener.umami_listener,
    aws_iam_role_policy_attachment.ecs_execution_policy,
    aws_iam_role_policy.ecs_secrets_policy,
    aws_cloudwatch_log_group.umami_log_group
  ]


}