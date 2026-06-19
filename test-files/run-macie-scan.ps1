# run-macie-scan.ps1 - Tạo và chạy Macie scan job ngay lập tức

Write-Host "🔍 TẠO MACIE SCAN JOB" -ForegroundColor Green
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Gray

# Lấy thông tin
try {
    $bucketName = terraform output -raw bucket_name
    $accountId = aws sts get-caller-identity --query Account --output text
    
    Write-Host "`n✅ Bucket: $bucketName" -ForegroundColor Cyan
    Write-Host "✅ Account: $accountId" -ForegroundColor Cyan
} catch {
    Write-Host "`n❌ Không thể lấy thông tin" -ForegroundColor Red
    exit 1
}

# Tạo job name với timestamp
$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$jobName = "manual-scan-$timestamp"

Write-Host "`n🚀 Đang tạo one-time scan job..." -ForegroundColor Yellow
Write-Host "   Job name: $jobName" -ForegroundColor Gray

# Tạo temp JSON file
$jobDefinition = @{
    bucketDefinitions = @(
        @{
            accountId = $accountId
            buckets = @($bucketName)
        }
    )
} | ConvertTo-Json -Compress -Depth 10

# Create job
try {
    $result = aws macie2 create-classification-job `
        --job-type ONE_TIME `
        --name $jobName `
        --s3-job-definition $jobDefinition `
        | ConvertFrom-Json
    
    $jobId = $result.jobId
    
    Write-Host "`n✅ Job đã được tạo thành công!" -ForegroundColor Green
    Write-Host "   Job ID: $jobId" -ForegroundColor Cyan
    Write-Host "   Status: RUNNING" -ForegroundColor Yellow
    
    # Show job URL
    $region = aws configure get region
    $jobUrl = "https://$region.console.aws.amazon.com/macie/home?region=$region#jobs/details/$jobId"
    Write-Host "`n🔗 View job in console:" -ForegroundColor Cyan
    Write-Host "   $jobUrl" -ForegroundColor White
    
    # Monitor job
    Write-Host "`n⏳ Đang monitor job progress..." -ForegroundColor Yellow
    Write-Host "   (Scan sẽ mất 15-30 phút. Nhấn Ctrl+C để thoát)" -ForegroundColor Gray
    Write-Host ""
    
    $startTime = Get-Date
    $lastStatus = ""
    
    while ($true) {
        try {
            $jobInfo = aws macie2 describe-classification-job --job-id $jobId | ConvertFrom-Json
            $status = $jobInfo.jobStatus
            $elapsed = [math]::Round(((Get-Date) - $startTime).TotalMinutes, 1)
            
            if ($status -ne $lastStatus) {
                $timestamp = Get-Date -Format "HH:mm:ss"
                
                $statusColor = switch ($status) {
                    "RUNNING" { "Yellow" }
                    "COMPLETE" { "Green" }
                    "CANCELLED" { "Red" }
                    "USER_PAUSED" { "Yellow" }
                    default { "Cyan" }
                }
                
                Write-Host "   [$timestamp] Status: $status (Elapsed: $elapsed min)" -ForegroundColor $statusColor
                $lastStatus = $status
            }
            
            if ($status -eq "COMPLETE") {
                Write-Host "`n   🎉 Job hoàn thành sau $elapsed phút!" -ForegroundColor Green
                
                # Show statistics
                if ($jobInfo.statistics) {
                    Write-Host "`n   📊 Statistics:" -ForegroundColor Cyan
                    Write-Host "      • Objects processed: $($jobInfo.statistics.approximateNumberOfObjectsToProcess)" -ForegroundColor Gray
                }
                break
            }
            
            if ($status -eq "CANCELLED" -or $status -eq "USER_PAUSED") {
                Write-Host "`n   ⚠️  Job đã dừng: $status" -ForegroundColor Yellow
                break
            }
            
            Start-Sleep -Seconds 30
            
        } catch {
            Write-Host "`n   ❌ Lỗi khi check status: $($_.Exception.Message)" -ForegroundColor Red
            break
        }
    }
    
    # Get findings after job completes
    if ($lastStatus -eq "COMPLETE") {
        Write-Host "`n🔍 Đang lấy findings..." -ForegroundColor Cyan
        Start-Sleep -Seconds 10  # Wait for findings to be indexed
        
        try {
            $findingsList = aws macie2 list-findings `
                --sort-criteria '{\"attributeName\":\"severity.description\",\"orderBy\":\"DESC\"}' `
                | ConvertFrom-Json
            
            if ($findingsList.findingIds.Count -gt 0) {
                Write-Host "   ✅ Tìm thấy $($findingsList.findingIds.Count) finding(s)!" -ForegroundColor Green
                
                Write-Host "`n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Gray
                Write-Host "📋 CHI TIẾT FINDINGS" -ForegroundColor Yellow
                Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Gray
                
                # Show top 5 findings
                $topFindings = $findingsList.findingIds | Select-Object -First 5
                
                foreach ($findingId in $topFindings) {
                    $detail = aws macie2 get-findings --finding-ids $findingId | ConvertFrom-Json
                    $finding = $detail.findings[0]
                    
                    $severityColor = switch ($finding.severity.description) {
                        "High" { "Red" }
                        "Medium" { "Yellow" }
                        "Low" { "Gray" }
                        default { "White" }
                    }
                    
                    Write-Host "`n🔴 Finding:" -ForegroundColor White
                    Write-Host "   Severity: $($finding.severity.description)" -ForegroundColor $severityColor
                    Write-Host "   Type: $($finding.type)" -ForegroundColor Cyan
                    Write-Host "   Bucket: $($finding.resourcesAffected.s3Bucket.name)" -ForegroundColor Gray
                    Write-Host "   Object: $($finding.resourcesAffected.s3Object.key)" -ForegroundColor Gray
                    Write-Host "   Description: $($finding.description)" -ForegroundColor DarkGray
                }
                
                Write-Host "`n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Gray
                
            } else {
                Write-Host "   ⚠️  Chưa có findings" -ForegroundColor Yellow
                Write-Host "   Đợi thêm vài phút và check lại" -ForegroundColor Gray
            }
        } catch {
            Write-Host "   ⚠️  Không thể lấy findings: $($_.Exception.Message)" -ForegroundColor Yellow
        }
    }
    
} catch {
    Write-Host "`n❌ Lỗi khi tạo job:" -ForegroundColor Red
    Write-Host "   $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Next steps
Write-Host "`n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Gray
Write-Host "📚 TIẾP THEO" -ForegroundColor Green
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Gray

Write-Host "`n1. Xem findings trong AWS Console:" -ForegroundColor Cyan
Write-Host "   https://console.aws.amazon.com/macie/home?region=$region#findings" -ForegroundColor White

Write-Host "`n2. Kiểm tra email cảnh báo:" -ForegroundColor Cyan
Write-Host "   Email: vovudn95@gmail.com" -ForegroundColor White
Write-Host "   Subject: AWS Notification - Amazon Macie" -ForegroundColor Gray
Write-Host "   (Check spam folder nếu không thấy)" -ForegroundColor Gray

Write-Host "`n3. List tất cả findings:" -ForegroundColor Cyan
Write-Host "   aws macie2 list-findings" -ForegroundColor White

Write-Host "`n4. Upload thêm test files:" -ForegroundColor Cyan
Write-Host "   .\test-files\upload-test-files.ps1" -ForegroundColor White

Write-Host "`n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Gray
Write-Host "✅ HOÀN TẤT!" -ForegroundColor Green
