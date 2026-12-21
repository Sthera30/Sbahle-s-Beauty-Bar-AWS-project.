# Here we are creating the security group for our task

resource "aws_security_group" "ecs_tasks" {
  name        = "${var.project}-ecs-tasks-sg"
  description = "Security group for ECS tasks"
  vpc_id      = var.vpc_id

  # Allow incoming HTTP traffic from the ALB
  ingress {
    description     = "Allow HTTP traffic from ALB"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [var.alb_security_group_id]
  }

  # Allow all outgoing traffic
  # The reason we need an outgoing network traffic is because
  # our task might need to communicate with the database or it might need to pull an image from an ECR 
  # so we need to initiate an outgoing traffic so that it can communicate with the database or our ECR repo?
  egress {
    description = "Allow all outgoing traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project}-ecs-tasks-sg"
  }
}

resource "aws_iam_role" "ecs_task_execution" {
  name = "${var.project}-ecs-task-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "${var.project}-ecs-task-execution-role"
  }
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution" {
  role       = aws_iam_role.ecs_task_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_ecs_task_definition" "this" {
  family                   = var.project
  requires_compatibilities = ["EC2"]
  network_mode             = "awsvpc"
  execution_role_arn       = aws_iam_role.ecs_task_execution.arn

  cpu    = 256
  memory = 256

  container_definitions = jsonencode([
    {
      name      = var.project
      image     = "${var.ecr_repository_url}:latest"
      essential = true # means if rhe container stops, the task is considered stopped

      portMappings = [
        {
          containerPort = 80
          hostPort      = 80
          protocol      = "tcp"
        }
      ]

      # We want our task definition to send the Application logs to the CloudWatch Log group

      logConfiguration = {
        logDriver = "awslogs"

        options = {
          "awslogs-group"         = var.log_group_name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "website"
        }
      }
    }
  ])
}

# Keep two tasks running
# If the load balancer notices task one is unhealthy then it will direct visitors to task 2
# ECS will automatically launch a new task

resource "aws_ecs_service" "this" {
  name            = "${var.project}-service"
  cluster         = var.cluster_arn
  task_definition = aws_ecs_task_definition.this.arn
  desired_count   = 1
  force_delete    = true

  # in real production, you'd have to turn it on ["Enable it"]  => 
  # When it is enabled, ECS Watches the zones, if one zone has more tasks than the other
  # Then ECS will start a nw fill the other zone so that 

  availability_zone_rebalancing      = "DISABLED"
  deployment_minimum_healthy_percent = 0   # ECS is allowed to stop the old task before the new one is ready
  deployment_maximum_percent         = 100 # ECS is not allowed to start the new task alongside the old one

  capacity_provider_strategy {
    capacity_provider = var.capacity_provider_name
    weight            = 1
    base              = 1
  }


  network_configuration {
    subnets          = var.private_subnet_ids
    security_groups  = [aws_security_group.ecs_tasks.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = var.target_group_arn
    container_name   = var.project
    container_port   = 80
  }

  # Do not include the task's definition field

  lifecycle {
    ignore_changes = [task_definition]
  }


}
