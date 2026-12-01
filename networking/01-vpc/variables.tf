variable "aws_region" {
  type        = string
  description = "Resources deployment region"
}

variable "project" {
  type        = string
  description = "Project title"
}

variable "environment" {
  type        = string
  description = "Resource deployment environment"

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment must be dev or prod"
  }
}

variable "lab" {
  type        = string
  description = "Lab title"
}

variable "vpc_cidr_block" {
  type        = string
  description = "CIDR block for the VPC"
}

variable "subnets" {
  description = "Subnet configurations"

  type = map(object({
    cidr              = string
    availability_zone = string
    tier              = string
  }))
}