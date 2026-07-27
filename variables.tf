variable "aws_region" {
  description = "AWS Region in which resources are created."
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Short name used in AWS resource names."
  type        = string
  default     = "resume-webapp"
}

variable "environment" {
  description = "Deployment environment."
  type        = string
  default     = "dev"
}

variable "owner" {
  description = "Owner tag value."
  type        = string
  default     = "riya-ranjan"
}

variable "vpc_cidr" {
  description = "CIDR range of the VPC."
  type        = string
  default     = "10.20.0.0/16"
}

variable "instance_type" {
  description = "EC2 instance type used by the Auto Scaling group."
  type        = string
  default     = "t2.micro"
}

variable "desired_capacity" {
  description = "Desired number of web instances."
  type        = number
  default     = 2
}

variable "min_size" {
  description = "Minimum Auto Scaling group size."
  type        = number
  default     = 2
}

variable "max_size" {
  description = "Maximum Auto Scaling group size."
  type        = number
  default     = 4
}

