# upload-test-files.ps1 - Script upload các file test lên S3

Write-Host "[+] UPLOAD TEST FILES LEN S3" -ForegroundColor Green
Write-Host "--------------------------------------------------" -ForegroundColor Gray

# Lấy bucket name từ Terraform
try {
    $bucketName = terraform output -raw bucket_name
    Write-Host "`n[+] Bucket: $bucketName" -ForegroundColor Cyan
} catch {
    Write-Host "`n[-] Khong the lay bucket name tu Terraform" -ForegroundColor Red
    Write-Host "   Chay 'terraform apply' truoc" -ForegroundColor Yellow
    exit 1
}

# Kiểm tra test-files folder tồn tại
if (-not (Test-Path "test-files")) {
    Write-Host "`n[-] Thu muc test-files khong ton tai" -ForegroundColor Red
    exit 1
}

# Upload từng file
Write-Host "`n[*] Uploading files..." -ForegroundColor Yellow

$files = @(
    "credit-card-test.txt",
    "personal-info-test.txt", 
    "medical-records-test.txt",
    "financial-data-test.txt",
    "mixed-sensitive-data.csv"
)

$uploadCount = 0
foreach ($file in $files) {
    $localPath = "test-files\$file"
    
    if (Test-Path $localPath) {
        Write-Host "`n   Uploading: $file" -ForegroundColor Cyan
        
        try {
            aws s3 cp $localPath "s3://$bucketName/manual-test/$file"
            
            if ($LASTEXITCODE -eq 0) {
                Write-Host "   [+] Success!" -ForegroundColor Green
                $uploadCount++
            } else {
                Write-Host "   [-] Failed" -ForegroundColor Red
            }
        } catch {
            Write-Host "   [-] Error: $($_.Exception.Message)" -ForegroundColor Red
        }
    } else {
        Write-Host "`n   [!] File not found: $file" -ForegroundColor Yellow
    }
}

# Summary
Write-Host "`n--------------------------------------------------" -ForegroundColor Gray
Write-Host "[+] Uploaded $uploadCount/$($files.Count) files" -ForegroundColor Green

# List uploaded files
Write-Host "`n[*] Files trong bucket:" -ForegroundColor Cyan
aws s3 ls "s3://$bucketName/manual-test/" --recursive

Write-Host "`n[*] S3 Console:" -ForegroundColor Cyan
Write-Host "   https://s3.console.aws.amazon.com/s3/buckets/$bucketName" -ForegroundColor White

Write-Host "`n[*] Tiep theo:" -ForegroundColor Yellow
Write-Host "   1. Vao Macie Console: https://console.aws.amazon.com/macie/" -ForegroundColor Gray
Write-Host "   2. Go to Jobs > Chon job cua ban" -ForegroundColor Gray
Write-Host "   3. Click 'Run' de scan ngay" -ForegroundColor Gray
Write-Host "   4. Doi 15-30 phut de xem findings" -ForegroundColor Gray

Write-Host "--------------------------------------------------" -ForegroundColor Gray