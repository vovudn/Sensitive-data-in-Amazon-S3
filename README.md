# 🔒 Hệ thống Tự động Phát hiện Dữ liệu Nhạy cảm trong Amazon S3

Dự án này sử dụng Terraform để xây dựng một hệ thống tự động phát hiện và cảnh báo về dữ liệu nhạy cảm trong Amazon S3 sử dụng Amazon Macie, EventBridge và SNS.

## 🏗️ Kiến trúc Hệ thống

```
┌─────────────┐       ┌──────────────┐       ┌─────────────────┐
│   S3 Bucket │──────▶│ Amazon Macie │──────▶│  Macie Findings │
└─────────────┘       └──────────────┘       └─────────────────┘
                                                      │
                                                      ▼
┌─────────────┐       ┌──────────────┐       ┌─────────────────┐
│    Email    │◀──────│  Amazon SNS  │◀──────│  EventBridge    │
└─────────────┘       └──────────────┘       └─────────────────┘
```

## 📦 Các Dịch vụ AWS Được Sử dụng

1. **Amazon S3**: Lưu trữ dữ liệu với versioning được bật
2. **Amazon Macie**: Quét và phát hiện dữ liệu nhạy cảm
3. **Amazon EventBridge**: Lắng nghe và chuyển tiếp các findings
4. **Amazon SNS**: Gửi thông báo email khi phát hiện dữ liệu nhạy cảm
5. **AWS IAM**: Quản lý quyền truy cập

## 🚀 Cài đặt và Triển khai

### Yêu cầu

- Terraform >= 1.0
- AWS CLI đã cấu hình
- Tài khoản AWS với quyền đầy đủ

### Bước 1: Cấu hình biến

Sao chép file mẫu và cập nhật thông tin:

```bash
copy terraform.tfvars.example terraform.tfvars
```

Chỉnh sửa `terraform.tfvars`:

```hcl
aws_region  = "us-east-1"
bucket_name = "my-company-sensitive-data-2024"  # Tên duy nhất - Terraform sẽ TỰ TẠO
alert_email = "your-email@example.com"           # Email của bạn
environment = "dev"
```

**⚠️ Quan trọng về bucket_name**:
- Bạn chỉ cần **điền tên**, Terraform sẽ **tự động tạo** bucket
- KHÔNG cần tạo bucket trước trên AWS Console
- Tên phải duy nhất toàn cầu (không trùng với bucket nào trên thế giới)

### Bước 2: Khởi tạo Terraform

```bash
terraform init
```

### Bước 3: Xem trước thay đổi

```bash
terraform plan
```

### Bước 4: Triển khai hạ tầng

```bash
terraform apply
```

Nhập `yes` khi được yêu cầu xác nhận.

### Bước 5: Xác nhận đăng ký email

1. Kiểm tra hộp thư của bạn
2. Tìm email từ "AWS Notifications"
3. Nhấp vào link "Confirm subscription"

## 📊 Các File Dữ liệu Mẫu

Hệ thống tự động tạo 4 file mẫu để kiểm tra:

1. **credit-cards.txt**: Chứa số thẻ tín dụng mô phỏng
2. **personal-info.txt**: Chứa số an sinh xã hội và thông tin cá nhân
3. **medical-records.txt**: Chứa hồ sơ y tế
4. **normal-data.txt**: Dữ liệu thông thường (không nhạy cảm)

## 🔍 Cách Hoạt động

1. **Tải dữ liệu lên S3**: File được upload vào bucket S3
2. **Macie quét**: Job chạy định kỳ hàng ngày để quét dữ liệu
3. **Phát hiện**: Macie phát hiện các loại dữ liệu nhạy cảm:
   - Số thẻ tín dụng
   - Số an sinh xã hội (SSN)
   - Thông tin y tế
   - Thông tin cá nhân nhận dạng (PII)
4. **Tạo Finding**: Macie tạo finding khi phát hiện dữ liệu nhạy cảm
5. **EventBridge**: Lắng nghe findings và chuyển tiếp
6. **SNS**: Gửi email cảnh báo với thông tin chi tiết

## 📧 Định dạng Email Cảnh báo

Email cảnh báo sẽ chứa:

```
🚨 CẢNH BÁO: Phát hiện dữ liệu nhạy cảm trong S3!
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Mức độ nghiêm trọng: High
Loại phát hiện: SensitiveData:S3Object/Personal
Bucket: your-bucket-name
Object: test-data/credit-cards.txt
Thời gian: 2024-01-20T10:30:00Z
Mô tả: The object contains sensitive data
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Vui lòng kiểm tra và xử lý ngay lập tức!
```

## 🧪 Kiểm tra Hệ thống

### Chạy quét thủ công (Tùy chọn)

1. Đăng nhập AWS Console
2. Truy cập Amazon Macie
3. Vào "Jobs" và chọn job đã tạo
4. Nhấn "Run now" để chạy quét ngay lập tức

### Xem Findings

1. Truy cập Macie Console
2. Chọn "Findings" từ menu
3. Lọc theo severity: High, Medium
4. Xem chi tiết dữ liệu nhạy cảm được phát hiện

## 📁 Cấu trúc Dự án

```
.
├── main.tf                      # Cấu hình chính
├── variables.tf                 # Định nghĩa biến
├── outputs.tf                   # Output values
├── sample-data.tf              # Tạo dữ liệu mẫu
├── terraform.tfvars.example    # File mẫu cấu hình
├── terraform.tfvars            # Cấu hình thực tế (không commit)
└── README.md                   # Tài liệu này
```

## 🔐 Bảo mật

### Quyền IAM

Hệ thống tự động cấu hình các quyền cần thiết:

- Macie có quyền đọc S3 bucket
- EventBridge có quyền publish vào SNS
- S3 bucket chặn mọi truy cập công khai

### Best Practices

- ✅ Versioning được bật trên S3
- ✅ Chặn public access
- ✅ Encryption at rest (mặc định của S3)
- ✅ Least privilege access
- ✅ Monitoring và alerting

## 💰 Chi phí Ước tính

**Lưu ý**: Các dịch vụ này có chi phí. Ước tính cho môi trường test nhỏ:

- **S3**: ~$0.023/GB/tháng
- **Macie**: ~$1/GB quét + $0.50/1000 objects
- **EventBridge**: Miễn phí (< 1M events)
- **SNS**: $0.50/1M requests + $2/100K emails

**Khuyến nghị**: Xóa tài nguyên sau khi test để tránh chi phí không cần thiết.

## 🧹 Dọn dẹp Tài nguyên

Để xóa toàn bộ hạ tầng và tránh chi phí:

```bash
terraform destroy
```

**Lưu ý**: 
- Xác nhận `yes` khi được hỏi
- Macie findings sẽ bị xóa
- Dữ liệu trong S3 bucket sẽ bị xóa

## 🔧 Tùy chỉnh

### Thay đổi tần suất quét

Trong `main.tf`, thay đổi `schedule_frequency`:

```hcl
schedule_frequency {
  daily_schedule = true    # Hàng ngày
  # hoặc
  weekly_schedule = "SUNDAY"  # Hàng tuần
  # hoặc
  monthly_schedule = 1     # Hàng tháng (ngày đầu tiên)
}
```

### Thay đổi mức độ cảnh báo

Trong `main.tf`, điều chỉnh event pattern:

```hcl
detail = {
  severity = {
    description = ["High", "Medium", "Low"]  # Thêm "Low"
  }
}
```

### Thêm nhiều địa chỉ email

Thêm subscription mới trong `main.tf`:

```hcl
resource "aws_sns_topic_subscription" "macie_email_subscription_2" {
  topic_arn = aws_sns_topic.macie_alerts.arn
  protocol  = "email"
  endpoint  = "another-email@example.com"
}
```

## 📚 Tài liệu Tham khảo

- [Amazon Macie Documentation](https://docs.aws.amazon.com/macie/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS EventBridge](https://docs.aws.amazon.com/eventbridge/)
- [Amazon SNS](https://docs.aws.amazon.com/sns/)

## ⚠️ Lưu ý Quan trọng

1. **Tên Bucket phải duy nhất** trên toàn cầu AWS
2. **Xác nhận email subscription** để nhận cảnh báo
3. **Macie cần thời gian** để quét (có thể mất vài giờ cho lần đầu)
4. **Chi phí phát sinh** từ việc sử dụng Macie và S3
5. **Dữ liệu mẫu** chỉ để test, không chứa thông tin thật

## 🐛 Xử lý Lỗi Thường gặp

### Lỗi: Bucket name already exists

```
Error: creating S3 Bucket: BucketAlreadyExists
```

**Giải pháp**: Thay đổi `bucket_name` trong `terraform.tfvars` thành tên khác duy nhất.

### Lỗi: Macie not available in region

```
Error: Macie is not supported in this region
```

**Giải pháp**: Thay đổi `aws_region` thành region hỗ trợ Macie (us-east-1, us-west-2, eu-west-1, v.v.)

### Không nhận được email

**Kiểm tra**:
1. Đã xác nhận subscription chưa?
2. Kiểm tra spam folder
3. Macie đã tạo findings chưa? (kiểm tra Console)
4. EventBridge rule đã kích hoạt chưa?

### Macie chưa phát hiện dữ liệu nhạy cảm

**Nguyên nhân có thể**:
1. Job chưa chạy (quét định kỳ hàng ngày)
2. Dữ liệu không đủ rõ ràng
3. Cần đợi thêm thời gian

**Giải pháp**: Chạy job thủ công từ Console

## 📞 Hỗ trợ

Nếu gặp vấn đề:

1. Kiểm tra logs trong CloudWatch
2. Xem trạng thái trong AWS Console
3. Chạy `terraform plan` để xem cấu hình
4. Kiểm tra IAM permissions

## 📄 License

Dự án này được cung cấp như một ví dụ học tập và demo. Sử dụng tự do cho mục đích giáo dục và thương mại.

## 🙏 Đóng góp

Contributions, issues và feature requests đều được chào đón!

---

**Lưu ý**: Đây là hệ thống demo để học tập. Trong môi trường production, cần thêm:
- Encryption với KMS
- CloudTrail logging
- Backup và disaster recovery
- Multi-region deployment
- Advanced IAM policies
- Compliance reporting

**Chúc bạn triển khai thành công! 🎉**
