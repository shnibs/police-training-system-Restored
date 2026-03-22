# git-push.ps1
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "  PUSHING TO GITHUB" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""

$date = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
git add .
git commit -m "Backup $date"
git push

if ($?) {
    Write-Host ""
    Write-Host "✅ Successfully pushed to GitHub!" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "❌ Push failed" -ForegroundColor Red
}

Read-Host "`nPress Enter to exit"