# variables.tf - Định nghĩa các biến

variable "aws_region" {
  description = "AWS region để triển khai tài nguyên"
  type        = string
  default     = "us-east-1"
}

variable "bucket_name" {
  description = "Tên của S3 bucket (phải là duy nhất trên toàn cầu)"
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]*[a-z0-9]$", var.bucket_name))
    error_message = "Tên bucket phải bắt đầu và kết thúc bằng chữ thường hoặc số, và chỉ chứa chữ thường, số và dấu gạch ngang."
  }
}

variable "alert_email" {
  description = "Địa chỉ email để nhận cảnh báo từ Macie"
  type        = string
  validation {
    condition     = can(regex("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$", var.alert_email))
    error_message = "Vui lòng cung cấp địa chỉ email hợp lệ."
  }
}

variable "environment" {
  description = "Môi trường triển khai (dev, staging, production)"
  type        = string
  default     = "dev"
}
