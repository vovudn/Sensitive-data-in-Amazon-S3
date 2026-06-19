# sample-data.tf - Tạo file dữ liệu mẫu chứa thông tin nhạy cảm để kiểm tra

# File 1: Chứa số thẻ tín dụng mô phỏng
resource "aws_s3_object" "sample_credit_card" {
  bucket  = aws_s3_bucket.data_bucket.id
  key     = "test-data/credit-cards.txt"
  content = <<-EOT
    # File dữ liệu mẫu - Thông tin thẻ tín dụng
    Khách hàng: Nguyễn Văn A
    Số thẻ: 4532-1234-5678-9010
    Ngày hết hạn: 12/2025
    CVV: 123
    
    Khách hàng: Trần Thị B
    Số thẻ: 5425-2334-3010-9876
    Ngày hết hạn: 08/2026
    CVV: 456
    
    Khách hàng: Lê Văn C
    Số thẻ: 3782-822463-10005
    Ngày hết hạn: 03/2027
    CVV: 789
  EOT

  content_type = "text/plain"

  tags = {
    Name        = "Sample Credit Card Data"
    Environment = var.environment
    DataType    = "Test"
  }

  depends_on = [aws_s3_bucket.data_bucket]
}

# File 2: Chứa số an sinh xã hội mô phỏng
resource "aws_s3_object" "sample_ssn" {
  bucket  = aws_s3_bucket.data_bucket.id
  key     = "test-data/personal-info.txt"
  content = <<-EOT
    # File dữ liệu mẫu - Thông tin cá nhân
    
    Nhân viên: Phạm Thị D
    Số CMND: 123456789
    Số An sinh xã hội (US): 123-45-6789
    Ngày sinh: 15/03/1985
    Địa chỉ: 123 Đường ABC, Quận 1, TP.HCM
    
    Nhân viên: Hoàng Văn E
    Số CMND: 987654321
    Số An sinh xã hội (US): 987-65-4321
    Ngày sinh: 20/07/1990
    Địa chỉ: 456 Đường XYZ, Quận 3, TP.HCM
  EOT

  content_type = "text/plain"

  tags = {
    Name        = "Sample Personal Data"
    Environment = var.environment
    DataType    = "Test"
  }

  depends_on = [aws_s3_bucket.data_bucket]
}

# File 3: Chứa thông tin y tế mô phỏng
resource "aws_s3_object" "sample_medical" {
  bucket  = aws_s3_bucket.data_bucket.id
  key     = "test-data/medical-records.txt"
  content = <<-EOT
    # File dữ liệu mẫu - Hồ sơ y tế
    
    Bệnh nhân: Vũ Thị F
    Mã bệnh nhân: BN-2024-001
    Chẩn đoán: Viêm phổi
    Thuốc kê đơn: Amoxicillin 500mg
    Bác sĩ: Dr. Nguyễn G
    Ngày khám: 15/01/2024
    
    Bệnh nhân: Đặng Văn H
    Mã bệnh nhân: BN-2024-002
    Chẩn đoán: Đái tháo đường type 2
    Thuốc kê đơn: Metformin 850mg
    Bác sĩ: Dr. Trần I
    Ngày khám: 20/01/2024
  EOT

  content_type = "text/plain"

  tags = {
    Name        = "Sample Medical Data"
    Environment = var.environment
    DataType    = "Test"
  }

  depends_on = [aws_s3_bucket.data_bucket]
}

# File 4: File thông thường không chứa dữ liệu nhạy cảm
resource "aws_s3_object" "sample_normal" {
  bucket  = aws_s3_bucket.data_bucket.id
  key     = "test-data/normal-data.txt"
  content = <<-EOT
    # File dữ liệu thông thường
    
    Đây là file dữ liệu bình thường không chứa thông tin nhạy cảm.
    Nội dung này được sử dụng để so sánh với các file chứa dữ liệu nhạy cảm.
    
    Thông tin công ty:
    - Tên: Công ty TNHH ABC
    - Địa chỉ: 789 Đường DEF, Quận 7, TP.HCM
    - Điện thoại: (028) 1234 5678
    - Website: www.example.com
  EOT

  content_type = "text/plain"

  tags = {
    Name        = "Sample Normal Data"
    Environment = var.environment
    DataType    = "Test"
  }

  depends_on = [aws_s3_bucket.data_bucket]
}

# Output thông tin về các file đã tải lên
output "sample_files_uploaded" {
  description = "Danh sách các file mẫu đã tải lên"
  value = {
    credit_cards    = "s3://${aws_s3_bucket.data_bucket.id}/${aws_s3_object.sample_credit_card.key}"
    personal_info   = "s3://${aws_s3_bucket.data_bucket.id}/${aws_s3_object.sample_ssn.key}"
    medical_records = "s3://${aws_s3_bucket.data_bucket.id}/${aws_s3_object.sample_medical.key}"
    normal_data     = "s3://${aws_s3_bucket.data_bucket.id}/${aws_s3_object.sample_normal.key}"
  }
}
