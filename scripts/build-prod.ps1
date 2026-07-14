$ErrorActionPreference = "Stop"

Set-Location "$PSScriptRoot\..\backend"
mvn -s maven-settings.xml clean package -DskipTests

Set-Location "$PSScriptRoot\..\frontend"
npm.cmd install
npm.cmd run build

Write-Host "Production build completed."
