variable "aws_region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Short name used to prefix every resource."
  type        = string
  default     = "tc3-iac"
}

variable "environment" {
  description = "Environment tag."
  type        = string
  default     = "dev"
}

variable "instance_type" {
  description = "EC2 instance type. t3.micro is free-tier eligible."
  type        = string
  default     = "t3.micro"
}

variable "ssh_ingress_cidr" {
  description = "CIDR allowed to reach port 22. Set to YOUR_IP/32 in terraform.tfvars."
  type        = string
  default     = "127.0.0.1/32"

  validation {
    condition     = var.ssh_ingress_cidr != "0.0.0.0/0"
    error_message = "Refusing to open SSH to the entire internet. Use YOUR_IP/32."
  }
}

variable "http_ingress_cidr" {
  description = "CIDR allowed to reach port 80. Public by design - the grader has to load the page."
  type        = string
  default     = "0.0.0.0/0"
}
