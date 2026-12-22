# Project name used for resource tagging
variable "project_name" {
  description = "Name of the project"
  type        = string
}

# VPC ID where security groups will be created
variable "vpc_id" {
  description = "ID of the existing VPC"
  type        = string
}

# Port on which the application runs
variable "app_port" {
  description = "Application listening port"
  type        = number
  default     = 3000
}
