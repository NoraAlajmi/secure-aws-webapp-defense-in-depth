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

      portMappings = [
        {
          containerPort = var.container_port
          protocol      = "tcp"
        }
      ]

      readonlyRootFilesystem = true

      # Matches app.py's os.environ["FLASK_SECRET_KEY"] - the app fails to
      # start (KeyError) if this isn't injected, so a missing/misnamed
      # secret shows up immediately as a failed task, not a silent gap.
      secrets = [
        {
          name      = "FLASK_SECRET_KEY"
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

resource "aws_ecs_service" "app" {
  name            = "${var.project_name}-app-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.app.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = [aws_subnet.private.id]
    security_groups  = [aws_security_group.fargate_task.id]
    assign_public_ip = false # the whole point of the private-subnet design
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.app.arn
    container_name   = "app"
    container_port   = var.container_port
  }

  # Give the task time to pass its first health check before ECS considers
  # a failed check a reason to kill it.
  health_check_grace_period_seconds = 30

  depends_on = [aws_lb_listener.http]

  tags = {
    Name = "${var.project_name}-app-service"
  }
}
