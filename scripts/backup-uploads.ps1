$ErrorActionPreference = "Stop"

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$source = if ($env:CXJC_UPLOAD_DIR) { $env:CXJC_UPLOAD_DIR } else { Join-Path $PSScriptRoot "..\backend\uploads" }
$backupDir = Join-Path $PSScriptRoot "..\backups\uploads"
$output = Join-Path $backupDir "uploads-$timestamp.zip"

New-Item -ItemType Directory -Force -Path $backupDir | Out-Null

if (Test-Path $source) {
  Compress-Archive -Path (Join-Path $source "*") -DestinationPath $output -Force
  Write-Host "Upload backup completed: $output"
} else {
  Write-Host "Upload directory does not exist: $source"
}
