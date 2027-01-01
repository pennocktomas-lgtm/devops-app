terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }

  backend "s3" {
    bucket       = "bpp-devops-s3-tf-bucket"
    key          = "devops-tf.tfstate"
    region       = "us-east-1"
    use_lockfile = true
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_ecr_repository" "aws-devops-tf" {
  name                 = "devops-app"
  image_tag_mutability = "IMMUTABLE"
  force_delete         = true
}

resource "aws_ecs_cluster" "aws-devops-ecs-cluster" {
  name = "devops-cluster"
}

data "aws_iam_role" "devops-iam" {
  name = "LabRole"
}

resource "aws_ecs_task_definition" "devops-task-def" {
  family                   = "devops-app"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = 256
  memory                   = 512
  execution_role_arn       = data.aws_iam_role.devops-iam.arn
  task_role_arn            = data.aws_iam_role.devops-iam.arn
  container_definitions = jsonencode([
    {
      name  = "app"
      image = "${aws_ecr_repository.aws-devops-tf.repository_url}:v1"
      portMappings = [
        { containerPort = 8000 }
      ]
    }
  ])
}

data "aws_vpc" "devops-vpc" {
  default = true
}

data "aws_subnets" "devops-subnets" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.devops-vpc.id]
  }
}

variable "my_ip" {
  type = string
}

resource "aws_security_group" "devops-sg" {
  name   = "devops-sg-1"
  vpc_id = data.aws_vpc.devops-vpc.id
  ingress {
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_ecs_service" "devops-ecs-service" {
  name            = "devops-ecs-service"
  cluster         = aws_ecs_cluster.aws-devops-ecs-cluster.id
  task_definition = aws_ecs_task_definition.devops-task-def.arn
  desired_count   = 1
  launch_type     = "FARGATE"
  network_configuration {
    subnets          = data.aws_subnets.devops-subnets.ids
    security_groups  = [aws_security_group.devops-sg.id]
    assign_public_ip = true
  }
}
