# backup_db.ps1
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "📦 Police Training System - Database Backup" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# Create backups directory if it doesn't exist
$backupDir = "database\backups"
if (!(Test-Path $backupDir)) {
    New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
    Write-Host "✅ Created backup directory: $backupDir" -ForegroundColor Green
}

# Get current date
$date = Get-Date -Format "yyyyMMdd_HHmmss"
$backupFile = "$backupDir\police_training_$date.sql"

Write-Host "💾 Backing up database to: $backupFile" -ForegroundColor Yellow

# Try different possible MySQL paths
$mysqlPaths = @(
    "C:\xampp\mysql\bin\mysqldump.exe",
    "C:\wamp64\bin\mysql\mysql5.7.36\bin\mysqldump.exe",
    "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysqldump.exe",
    "C:\Program Files (x86)\MySQL\MySQL Server 5.7\bin\mysqldump.exe",
    "mysqldump.exe"  # If in PATH
)

$mysqldump = $null
foreach ($path in $mysqlPaths) {
    if (Test-Path $path) {
        $mysqldump = $path
        break
    }
}

if ($mysqldump) {
    Write-Host "✅ Found mysqldump at: $mysqldump" -ForegroundColor Green
    
    # Prompt for password securely
    $cred = Get-Credential -Message "Enter MySQL password" -UserName "root"
    $password = $cred.GetNetworkCredential().Password
    
    # Run backup
    $command = "& `"$mysqldump`" -u root -p`"$password`" police_training"
    Invoke-Expression $command | Out-File -FilePath $backupFile -Encoding utf8
    
    if ($?) {
        $fileSize = (Get-Item $backupFile).Length / 1MB
        Write-Host "✅ Backup successful! Size: $([math]::Round($fileSize, 2)) MB" -ForegroundColor Green
        
        # Keep only last 5 backups
        $backups = Get-ChildItem "$backupDir\police_training_*.sql" | Sort-Object LastWriteTime -Descending
        if ($backups.Count -gt 5) {
            $backups | Select-Object -Skip 5 | Remove-Item
            Write-Host "🧹 Kept last 5 backups, cleaned up old ones" -ForegroundColor Yellow
        }
    } else {
        Write-Host "❌ Backup failed!" -ForegroundColor Red
    }
} else {
    Write-Host "❌ Could not find mysqldump.exe" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please install MySQL or provide the correct path." -ForegroundColor Yellow
    Write-Host "Common locations:" -ForegroundColor Yellow
    foreach ($path in $mysqlPaths) {
        Write-Host "  - $path" -ForegroundColor Gray
    }
}

Write-Host ""
Write-Host "=========================================" -ForegroundColor Cyan