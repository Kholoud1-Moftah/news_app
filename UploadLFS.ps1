# ===============================
# سكريبت رفع ملفات LFS دفعة-دفعة
# ===============================

# عدد الملفات في كل دفعة
$batchSize = 10

# جلب كل ملفات LFS
$files = git lfs ls-files | ForEach-Object { ($_ -split "`t")[1] }

$totalFiles = $files.Count
$current = 0

while ($current -lt $totalFiles) {
    $end = [Math]::Min($current + $batchSize - 1, $totalFiles - 1)
    $batchFiles = $files[$current..$end]

    # إضافة الملفات للـ commit
    git add $batchFiles
    git commit -m "Add LFS batch $([int]($current/$batchSize)+1)"

    # رفع الملفات مع إعادة المحاولة لو حصل خطأ
    $success = $false
    while (-not $success) {
        try {
            git push origin main
            $success = $true
        } catch {
            Write-Host "Push failed, retrying in 10 seconds..."
            Start-Sleep -Seconds 10
        }
    }

    $current += $batchSize
}
Write-Host "تم رفع جميع ملفات LFS بنجاح!"

