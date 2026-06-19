# 🧪 Test Files - Dữ liệu Nhạy cảm Mẫu

Thư mục này chứa các file test với **dữ liệu nhạy cảm giả lập** để test Amazon Macie.

## 📁 Các File Có sẵn

### 1. **credit-card-test.txt**
- **Nội dung**: Thông tin thẻ tín dụng
- **Số lượng**: 5 thẻ tín dụng
- **Loại**: VISA, Mastercard, Amex, Discover
- **Macie sẽ phát hiện**: ✅ Yes (High Severity)
- **Finding Type**: `SensitiveData:S3Object/Financial`

### 2. **personal-info-test.txt**
- **Nội dung**: Thông tin nhân viên
- **Số lượng**: 5 records
- **Bao gồm**: SSN, Driver License, DOB, Address
- **Macie sẽ phát hiện**: ✅ Yes (High Severity)
- **Finding Type**: `SensitiveData:S3Object/Personal`

### 3. **medical-records-test.txt**
- **Nội dung**: Hồ sơ bệnh nhân (HIPAA)
- **Số lượng**: 5 patient records
- **Bao gồm**: Medical Record Numbers, Insurance Info, Diagnosis
- **Macie sẽ phát hiện**: ✅ Yes (Medium/High Severity)
- **Finding Type**: `SensitiveData:S3Object/Personal`

### 4. **financial-data-test.txt**
- **Nội dung**: Thông tin tài khoản ngân hàng
- **Số lượng**: 6 accounts
- **Bao gồm**: Account numbers, Routing numbers, Credit cards
- **Macie sẽ phát hiện**: ✅ Yes (High Severity)
- **Finding Type**: `SensitiveData:S3Object/Financial`

### 5. **mixed-sensitive-data.csv**
- **Nội dung**: CSV file với nhiều loại dữ liệu nhạy cảm
- **Số lượng**: 10 customer records
- **Format**: Structured CSV
- **Bao gồm**: SSN, Credit Cards, Contact Info
- **Macie sẽ phát hiện**: ✅ Yes (High Severity)
- **Finding Type**: Multiple types

## 🚀 Cách Sử dụng

### Option 1: Dùng Script (Recommended)

```powershell
# Upload tất cả files
.\test-files\upload-test-files.ps1
```

Script sẽ:
- ✅ Tự động lấy bucket name từ Terraform
- ✅ Upload tất cả 5 files
- ✅ Verify upload thành công
- ✅ Show links để access

### Option 2: Upload Thủ công

```powershell
# Lấy bucket name
$bucket = terraform output -raw bucket_name

# Upload từng file
aws s3 cp test-files/credit-card-test.txt s3://$bucket/manual-test/
aws s3 cp test-files/personal-info-test.txt s3://$bucket/manual-test/
aws s3 cp test-files/medical-records-test.txt s3://$bucket/manual-test/
aws s3 cp test-files/financial-data-test.txt s3://$bucket/manual-test/
aws s3 cp test-files/mixed-sensitive-data.csv s3://$bucket/manual-test/

# Verify
aws s3 ls s3://$bucket/manual-test/
```

### Option 3: Upload 1 File để Test Nhanh

```powershell
$bucket = terraform output -raw bucket_name
aws s3 cp test-files/credit-card-test.txt s3://$bucket/quick-test/
```

## 📊 Kết quả Mong đợi

Sau khi Macie scan, bạn sẽ thấy:

| File | Findings | Severity | Reason |
|------|----------|----------|--------|
| credit-card-test.txt | ✅ Yes | 🔴 High | 5 credit card numbers |
| personal-info-test.txt | ✅ Yes | 🔴 High | 5 SSN + PII |
| medical-records-test.txt | ✅ Yes | 🟡 Medium-High | PHI + SSN |
| financial-data-test.txt | ✅ Yes | 🔴 High | Bank accounts + CC |
| mixed-sensitive-data.csv | ✅ Yes | 🔴 High | 10 SSN + 10 CC |

**Tổng cộng**: ~5-7 findings (có thể nhiều hơn)

## ⏱️ Timeline

```
Upload files → 0 min
    ↓
Run Macie job → 1 min
    ↓
Macie scanning → 15-30 min
    ↓
Findings created → 16-31 min
    ↓
Email alerts sent → 16-32 min
    ↓
✅ Check inbox
```

## 🔍 Verify Upload

```powershell
# List files
$bucket = terraform output -raw bucket_name
aws s3 ls s3://$bucket/ --recursive

# Download để verify
aws s3 cp s3://$bucket/manual-test/credit-card-test.txt downloaded.txt
type downloaded.txt
```

## 🧪 Sau khi Upload

### 1. Run Macie Scan

**Via Console**:
1. Go to: https://console.aws.amazon.com/macie/
2. Click "Jobs"
3. Select job `sensitive-data-detection-job`
4. Click "Run"

**Via CLI**:
```powershell
# Get job ID
$jobId = terraform output -raw macie_job_id

# Check status
aws macie2 describe-classification-job --job-id $jobId
```

### 2. Monitor Progress

```powershell
# Check job status
aws macie2 describe-classification-job --job-id $jobId --query "jobStatus"

# List findings (sau 15-30 phút)
aws macie2 list-findings
```

### 3. View Results

**Macie Console**:
- https://console.aws.amazon.com/macie/
- Click "Findings"
- Filter by severity

**Email**:
- Check inbox: vovudn95@gmail.com
- Look for "AWS Notification - Amazon Macie"

## ⚠️ Lưu ý Quan trọng

1. **Dữ liệu Giả lập**: Tất cả data là FAKE, không phải thông tin thật
2. **Chỉ để Test**: Không dùng data này cho production
3. **Clean Up**: Nhớ xóa files sau khi test xong
4. **Chi phí**: Macie tính phí theo data volume scanned

## 🗑️ Clean Up Test Files

```powershell
# Xóa tất cả test files
$bucket = terraform output -raw bucket_name
aws s3 rm s3://$bucket/manual-test/ --recursive

# Verify
aws s3 ls s3://$bucket/manual-test/
```

## 💡 Tips

1. **Upload ít files trước** để test nhanh
2. **Dùng credit-card-test.txt** cho test đầu tiên (dễ detect)
3. **Check SNS subscription** trước khi test
4. **Đợi ít nhất 20 phút** cho lần scan đầu
5. **Check spam folder** nếu không thấy email

## 🔗 Resources

- **S3 Console**: https://s3.console.aws.amazon.com/s3/buckets/lab-sensitive-s3-4403
- **Macie Console**: https://console.aws.amazon.com/macie/
- **SNS Console**: https://console.aws.amazon.com/sns/

## 📞 Need Help?

Xem:
- [FAQ.md](../FAQ.md) - Q1-Q27
- [TROUBLESHOOTING.md](../docs/TROUBLESHOOTING.md)
- [USAGE.md](../docs/USAGE.md)

---

**Happy Testing! 🧪**
