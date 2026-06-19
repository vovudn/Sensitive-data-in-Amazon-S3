# main.tf - Cấu hình chính cho hệ thống phát hiện dữ liệu nhạy cảm

terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    time = {
      source  = "hashicorp/time"
      version = "~> 0.9"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# Tạo S3 bucket để lưu trữ dữ liệu
resource "aws_s3_bucket" "data_bucket" {
  bucket = var.bucket_name

  tags = {
    Name        = "Sensitive Data Detection Bucket"
    Environment = var.environment
    Purpose     = "Macie Scanning"
  }
}

# Bật versioning cho bucket
resource "aws_s3_bucket_versioning" "data_bucket_versioning" {
  bucket = aws_s3_bucket.data_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Chặn public access
resource "aws_s3_bucket_public_access_block" "data_bucket_pab" {
  bucket = aws_s3_bucket.data_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Kích hoạt Amazon Macie
resource "aws_macie2_account" "macie" {
  finding_publishing_frequency = "FIFTEEN_MINUTES"
  status                       = "ENABLED"
}

# Đợi IAM service-linked role propagate (tránh lỗi ValidationException)
resource "time_sleep" "wait_for_macie_role" {
  depends_on = [aws_macie2_account.macie]
  
  create_duration = "90s"  # Đợi 90 giây
}

# Tạo Classification Job trong Macie
resource "aws_macie2_classification_job" "sensitive_data_job" {
  job_type = "SCHEDULED"
  name     = "sensitive-data-detection-job"
  
  s3_job_definition {
    bucket_definitions {
      account_id = data.aws_caller_identity.current.account_id
      buckets    = [aws_s3_bucket.data_bucket.id]
    }
  }

  schedule_frequency {
    daily_schedule = true
  }

  job_status = "RUNNING"

  description = "Quét định kỳ hàng ngày để phát hiện dữ liệu nhạy cảm"

  tags = {
    Name        = "Sensitive Data Detection Job"
    Environment = var.environment
  }

  depends_on = [
    aws_macie2_account.macie,
    aws_s3_bucket.data_bucket,
    time_sleep.wait_for_macie_role  # Đợi IAM role sẵn sàng
  ]
}

# Tạo SNS Topic cho thông báo
resource "aws_sns_topic" "macie_alerts" {
  name         = "macie-sensitive-data-alerts"
  display_name = "Macie Sensitive Data Alerts"

  tags = {
    Name        = "Macie Alerts Topic"
    Environment = var.environment
  }
}

# Tạo SNS Topic Policy để cho phép EventBridge publish
resource "aws_sns_topic_policy" "macie_alerts_policy" {
  arn = aws_sns_topic.macie_alerts.arn

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowEventBridgePublish"
        Effect = "Allow"
        Principal = {
          Service = "events.amazonaws.com"
        }
        Action   = "SNS:Publish"
        Resource = aws_sns_topic.macie_alerts.arn
      }
    ]
  })
}

# Tạo Email Subscription cho SNS Topic
resource "aws_sns_topic_subscription" "macie_email_subscription" {
  topic_arn = aws_sns_topic.macie_alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email

  depends_on = [aws_sns_topic.macie_alerts]
}

# Tạo EventBridge Rule để lắng nghe Macie Findings
resource "aws_cloudwatch_event_rule" "macie_findings" {
  name        = "macie-sensitive-data-findings"
  description = "Capture Macie sensitive data findings"

  event_pattern = jsonencode({
    source      = ["aws.macie"]
    detail-type = ["Macie Finding"]
    detail = {
      severity = {
        description = ["High", "Medium"]
      }
    }
  })

  tags = {
    Name        = "Macie Findings Rule"
    Environment = var.environment
  }
}

# Kết nối EventBridge Rule với SNS Topic
resource "aws_cloudwatch_event_target" "sns_target" {
  rule      = aws_cloudwatch_event_rule.macie_findings.name
  target_id = "SendToSNS"
  arn       = aws_sns_topic.macie_alerts.arn

  input_transformer {
    input_paths = {
      severity    = "$.detail.severity.description"
      type        = "$.detail.type"
      bucket      = "$.detail.resourcesAffected.s3Bucket.name"
      object      = "$.detail.resourcesAffected.s3Object.key"
      time        = "$.time"
      description = "$.detail.description"
    }
    input_template = <<EOF
"🚨 CẢNH BÁO: Phát hiện dữ liệu nhạy cảm trong S3!"
"━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
"Mức độ nghiêm trọng: <severity>"
"Loại phát hiện: <type>"
"Bucket: <bucket>"
"Object: <object>"
"Thời gian: <time>"
"Mô tả: <description>"
"━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
"Vui lòng kiểm tra và xử lý ngay lập tức!"
EOF
  }
}

# Data source để lấy thông tin account hiện tại
data "aws_caller_identity" "current" {}
