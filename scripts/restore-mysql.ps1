param(
  [Parameter(Mandatory = $true)]
  [string]$SqlFile
)

$ErrorActionPreference = "Stop"

$mysqlUser = if ($env:MYSQL_USERNAME) { $env:MYSQL_USERNAME } else { "root" }
$mysqlPassword = if ($env:MYSQL_PASSWORD) { $env:MYSQL_PASSWORD } else { "123456" }
$mysqlDatabase = if ($env:MYSQL_DATABASE) { $env:MYSQL_DATABASE } else { "cxjc" }

cmd /c "mysql --default-character-set=utf8mb4 -u$mysqlUser -p$mysqlPassword $mysqlDatabase < ""$SqlFile"""

Write-Host "MySQL restore completed: $SqlFile"
