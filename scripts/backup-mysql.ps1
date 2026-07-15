$ErrorActionPreference = "Stop"

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backupDir = Join-Path $PSScriptRoot "..\backups\mysql"
New-Item -ItemType Directory -Force -Path $backupDir | Out-Null

$mysqlUser = if ($env:MYSQL_USERNAME) { $env:MYSQL_USERNAME } else { "root" }
$mysqlPassword = if ($env:MYSQL_PASSWORD) { $env:MYSQL_PASSWORD } else { "123456" }
$mysqlDatabase = if ($env:MYSQL_DATABASE) { $env:MYSQL_DATABASE } else { "cxjc" }
$output = Join-Path $backupDir "$mysqlDatabase-$timestamp.sql"

mysqldump "-u$mysqlUser" "-p$mysqlPassword" --default-character-set=utf8mb4 --single-transaction --routines --triggers $mysqlDatabase | Out-File -FilePath $output -Encoding utf8

Write-Host "MySQL backup completed: $output"
