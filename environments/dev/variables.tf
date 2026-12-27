variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for dev"
  type        = string
}

variable "instance_name" {
  description = "EC2 Name tag for dev"
  type        = string
}