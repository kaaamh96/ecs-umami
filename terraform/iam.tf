

data "aws_iam_policy_document" "ecs_assume_role" {

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }

}







resource "aws_iam_role" "ecs_task_execution_role" {

  name               = "umami-ecs-task-execution-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_assume_role.json

}


resource "aws_iam_role_policy_attachment" "ecs_execution_policy" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}



# secrets manager permissions 

data "aws_iam_policy_document" "ecs_secrets_access" {
  statement {
    effect = "Allow"

    actions = [
      "secretsmanager:GetSecretValue"
    ]

    resources = [
      aws_secretsmanager_secret.umami_app_secret.arn,
      aws_secretsmanager_secret.umami_database_url.arn
    ]
  }
}


resource "aws_iam_role_policy" "ecs_secrets_policy" {
  name   = "umami-secrets-access"
  role   = aws_iam_role.ecs_task_execution_role.id
  policy = data.aws_iam_policy_document.ecs_secrets_access.json
}
