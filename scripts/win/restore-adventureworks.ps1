<#
.SYNOPSIS
    Restores AdventureWorks2025.bak into the mssql-learn container.
    Place AdventureWorks2025.bak in the ./backups/ directory first.
#>
$envFile = Join-Path $PSScriptRoot "..\..\docker\.env"
foreach ($line in Get-Content $envFile) {
    if ($line -match '^([^=#]+)=(.*)$') {
        [System.Environment]::SetEnvironmentVariable($Matches[1].Trim(), $Matches[2].Trim(), 'Process')
    }
}

$password = $env:SA_PASSWORD
if (-not $password) {
    Write-Error "SA_PASSWORD not found in $envFile"
    exit 1
}

$bakPath = Join-Path $PSScriptRoot "..\..\backups\AdventureWorks2025.bak"
if (-not (Test-Path $bakPath)) {
    Write-Error "AdventureWorks2025.bak not found at $bakPath. See data/adventureworks/README.md for download instructions."
    exit 1
}

Write-Host "Restoring AdventureWorks2025 -- this takes ~30 seconds..." -ForegroundColor Cyan

$sql = "RESTORE DATABASE [AdventureWorks2025] FROM DISK = N'/var/opt/mssql/backups/AdventureWorks2025.bak' WITH MOVE N'AdventureWorks' TO N'/var/opt/mssql/data/AdventureWorks2025.mdf', MOVE N'AdventureWorks_log' TO N'/var/opt/mssql/data/AdventureWorks2025_log.ldf', REPLACE, STATS = 10;
GO
-- AdventureWorks2025 ships with SQL Server 2025 defaults that change what the
-- internals lessons (16, 17) show. Match the AdventureWorks2022 behaviour they teach:
-- optimized locking OFF (else no KEY locks and no lock escalation), ADR OFF, Query Store OFF,
-- and the DDL-logging trigger disabled (else every CREATE/ALTER prints a message).
ALTER DATABASE [AdventureWorks2025] SET OPTIMIZED_LOCKING = OFF WITH ROLLBACK IMMEDIATE;
ALTER DATABASE [AdventureWorks2025] SET ACCELERATED_DATABASE_RECOVERY = OFF WITH ROLLBACK IMMEDIATE;
ALTER DATABASE [AdventureWorks2025] SET QUERY_STORE = OFF;
GO
USE [AdventureWorks2025];
DISABLE TRIGGER [ddlDatabaseTriggerLog] ON DATABASE;
"

$container = if (Get-Command podman -ErrorAction SilentlyContinue) { "podman" } else { "docker" }
$sql | & $container exec -i mssql-learn /opt/mssql-tools18/bin/sqlcmd `
    -S localhost -U sa -P $password -No -b

if ($LASTEXITCODE -eq 0) {
    Write-Host "Restore complete." -ForegroundColor Green
} else {
    Write-Error "Restore failed (exit code $LASTEXITCODE)."
    exit $LASTEXITCODE
}
