#!/usr/bin/env bash
# Restores AdventureWorks2025.bak into the mssql-learn container.
# Place AdventureWorks2025.bak in the backups/ directory first.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
ENV_FILE="$REPO_ROOT/docker/.env"
BAK_PATH="$REPO_ROOT/backups/AdventureWorks2025.bak"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "ERROR: .env not found at $ENV_FILE" >&2
  exit 1
fi

SA_PASSWORD=$(grep -E '^SA_PASSWORD=' "$ENV_FILE" | cut -d= -f2-)
if [[ -z "$SA_PASSWORD" ]]; then
  echo "ERROR: SA_PASSWORD not found in $ENV_FILE" >&2
  exit 1
fi

if [[ ! -f "$BAK_PATH" ]]; then
  echo "ERROR: AdventureWorks2025.bak not found at $BAK_PATH" >&2
  echo "See data/adventureworks/README.md for download instructions." >&2
  exit 1
fi

CONTAINER=$(command -v podman &>/dev/null && echo podman || echo docker)
echo "Restoring AdventureWorks2025 -- this takes ~30 seconds..."

echo "RESTORE DATABASE [AdventureWorks2025] \
FROM DISK = N'/var/opt/mssql/backups/AdventureWorks2025.bak' \
WITH MOVE N'AdventureWorks' TO N'/var/opt/mssql/data/AdventureWorks2025.mdf', \
     MOVE N'AdventureWorks_log' TO N'/var/opt/mssql/data/AdventureWorks2025_log.ldf', \
     REPLACE, STATS = 10;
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
DISABLE TRIGGER [ddlDatabaseTriggerLog] ON DATABASE;" \
| "$CONTAINER" exec -i mssql-learn /opt/mssql-tools18/bin/sqlcmd \
    -S localhost -U sa -P "$SA_PASSWORD" -No -b

echo "Restore complete."
