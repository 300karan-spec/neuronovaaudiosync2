$dest = Join-Path $env:USERPROFILE "Desktop\audiosync_files"
$zipPath = Join-Path $env:USERPROFILE "Desktop\audiosync_files.zip"

Write-Host "Destination folder: $dest"
Write-Host "Target zip: $zipPath"

if (-not (Test-Path $dest)) {
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
}

$files = Get-ChildItem -Path "D:\Neuronova_AudioBackup" -Recurse -Include BootReceiver.*,BackupScheduler.*,BackupJobService.*,AudioFileScanner.*,TelegramClient.*,SecureStorage.*,AndroidManifest.xml,build.gradle,build.gradle.kts,*Database*.java,*Database*.kt,*DbHelper*.*,*Developer*.*,activity_setting.xml |
    Where-Object { $_.FullName -notmatch '\\build\\|\\.gradle\\|\\.idea\\' }

foreach ($f in $files) {
    Write-Host "Copying: $($f.FullName)"
    Copy-Item -LiteralPath $f.FullName -Destination $dest -Force
}

# Also include our Architecture and Automation guide
if (Test-Path "D:\Neuronova_AudioBackup\ARCHITECTURE_AND_AUTOMATION_GUIDE.md") {
    Copy-Item "D:\Neuronova_AudioBackup\ARCHITECTURE_AND_AUTOMATION_GUIDE.md" -Destination $dest -Force
}
if (Test-Path "D:\Neuronova_AudioBackup\version_audiobackup.json") {
    Copy-Item "D:\Neuronova_AudioBackup\version_audiobackup.json" -Destination $dest -Force
}

if (Test-Path $zipPath) {
    Remove-Item $zipPath -Force
}

Compress-Archive -Path (Join-Path $dest "*") -DestinationPath $zipPath -Force

Write-Host "`n=== COMPLETED SUCCESSFULLY ==="
Get-Item $zipPath | Select-Object FullName, Length, LastWriteTime
Get-ChildItem $dest | Select-Object Name, Length
