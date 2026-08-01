# Container Insights left disabled by default - it bills separately per
# CloudWatch metric and isn't needed to demonstrate this architecture.
# Documented limitation, not an oversight.
resource "aws_ecs_cluster" "main" {
  #checkov:skip=CKV_AWS_65:Container Insights costs ~$4.80/month even for a single cluster/service/task (16 custom metrics x $0.30/metric, verified against current CloudWatch pricing) with no session-scoped way to disable it automatically. Not justified for a cost-controlled portfolio lab where ECS console screenshots already demonstrate the deployment. Documented in docs/SECURITY-CONTROLS.md.
  name = "${var.project_name}-cluster"

  tags = {
    Name = "${var.project_name}-cluster"
  }
}

resource "aws_ecs_task_definition" "app" {
  family                   = "${var.project_name}-app"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc" # required for Fargate; also what makes the private-subnet, no-public-IP task design possible
  cpu                      = var.task_cpu
  memory                   = var.task_memory
  execution_role_arn       = aws_iam_role.ecs_task_execution.arn
  task_role_arn            = aws_iam_role.ecs_task.arn

  container_definitions = jsonencode([
    {
      name      = "app"
      image     = "${aws_ecr_repository.app.repository_url}:${var.container_image_tag}"
      essential = true

      # No image has been pushed to ECR yet as of this checkpoint - this
      # task definition is valid Terraform but cannot actually run until
      # CI/CD pushes a real image (a future checkpoint).

      portMappings = [
        {
          containerPort = var.container_port
          protocol      = "tcp"
        }
      ]

      readonlyRootFilesystem = true

      secrets = [
        {
          name      = "APP_SECRET"
          valueFrom = aws_secretsmanager_secret.app.arn
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.app.name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "app"
        }
      }
    }
  ])

  tags = {
    Name = "${var.project_name}-app-task"
  }
}
