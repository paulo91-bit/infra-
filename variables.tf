variable "aws_region" {
  default = "us-east-1"
}

variable "app_name" {
  default = "kinetix-engine"
}

variable "environment" {
  default = "prod"
}

variable "container_port" {
  default = 8000
}

variable "task_cpu" {
  default = "1024"  # 1 vCPU
}

variable "task_memory" {
  default = "2048"  # 2GB
}

variable "desired_count" {
  default = 1
}

variable "s3_bucket" {
  default = "kinetix-engine-outputs-victor"
}

variable "openai_api_key" {
  sensitive = true
}
