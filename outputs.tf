# outputs.tf - Định nghĩa các output values

output "bucket_name" {
  description = "Tên của S3 bucket đã tạo"
  value       = aws_s3_bucket.data_bucket.id
}

output "bucket_arn" {
  description = "ARN của S3 bucket"
  value       = aws_s3_bucket.data_bucket.arn
}

output "macie_job_id" {
  description = "ID của Macie Classification Job"
  value       = aws_macie2_classification_job.sensitive_data_job.job_id
}

output "macie_job_status" {
  description = "Trạng thái của Macie Classification Job"
  value       = aws_macie2_classification_job.sensitive_data_job.job_status
}

output "sns_topic_arn" {
  description = "ARN của SNS Topic cho cảnh báo"
  value       = aws_sns_topic.macie_alerts.arn
}

output "eventbridge_rule_name" {
  description = "Tên của EventBridge Rule"
  value       = aws_cloudwatch_event_rule.macie_findings.name
}

output "alert_email" {
  description = "Địa chỉ email nhận cảnh báo"
  value       = var.alert_email
  sensitive   = true
}

output "instructions" {
  description = "Hướng dẫn sử dụng"
  value = <<-EOT
  
  ✅ Hệ thống đã được triển khai thành công!
  
  📋 Các bước tiếp theo:
  
  1. Xác nhận đăng ký email:
     - Kiểm tra hộp thư email: ${var.alert_email}
     - Tìm email từ AWS Notifications
     - Nhấp vào link "Confirm subscription"
  
  2. Tải lên dữ liệu mẫu để kiểm tra:
     - Sử dụng file sample-data.txt được tạo sẵn
     - Hoặc tải lên file của bạn vào bucket: ${aws_s3_bucket.data_bucket.id}
  
  3. Chờ Macie quét dữ liệu:
     - Macie sẽ quét theo lịch hàng ngày
     - Có thể chạy quét thủ công từ AWS Console
  
  4. Nhận cảnh báo:
     - Khi phát hiện dữ liệu nhạy cảm, bạn sẽ nhận email
     - Kiểm tra Macie Console để xem chi tiết findings
  
  🔗 Tài nguyên hữu ích:
  - S3 Bucket: https://s3.console.aws.amazon.com/s3/buckets/${aws_s3_bucket.data_bucket.id}
  - Macie Console: https://console.aws.amazon.com/macie/
  - SNS Topic: https://console.aws.amazon.com/sns/v3/home?region=${var.aws_region}#/topic/${aws_sns_topic.macie_alerts.arn}
  
  EOT
}
