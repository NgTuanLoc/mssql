# AdventureWorks2025 database project

SDK-style SQL project (`Microsoft.Build.Sql`) holding the schema of the `AdventureWorks2025`
database in the `mssql-learn` container. `src/` was generated with `sqlpackage /Action:Extract`
(one file per object, grouped by schema and object type). The `claude_ro` login/user was left out:
it belongs to the environment, not the schema.

Open in VS Code: the **Database Projects** view (SQL Database Projects extension) picks up
`AdventureWorks2025.sqlproj`. Right-click it for Build, Publish and Schema Compare.

## One-time setup

```bash
dotnet tool install -g microsoft.sqlpackage
```

`sqlpackage` and the build target .NET 10; with only .NET 11 installed every command below runs
with `DOTNET_ROLL_FORWARD=Major` (set in step 0).

## Workflow

Edit the `.sql` files in `src/` (always `CREATE ...`, never `ALTER`), then copy-paste the steps
below. Each block runs on its own; run step 0 once per terminal.

### 0. Session setup

```bash
cd ~/Desktop/mssql/database/AdventureWorks2025
set -a; . ../../docker/.env; set +a
export DOTNET_ROLL_FORWARD=Major
docker compose -f ../../docker/docker-compose.yml up -d

# Database to compare against / publish to: the lessons' database. Publish applies only what
# differs from src/ (your edits), and never drops objects unless asked (see step 3).
TARGET_DB=AdventureWorks2025

SQLPKG_TARGET=(
  /TargetServerName:localhost,1433 /TargetUser:sa /TargetPassword:"$SA_PASSWORD"
  /TargetTrustServerCertificate:True /TargetDatabaseName:"$TARGET_DB"
  /p:ScriptDatabaseOptions=False
)
```

`ScriptDatabaseOptions=False` keeps publish from resetting database settings (Query Store,
`PAGE_VERIFY`, recovery model) to the project's template defaults; lessons 16–17 depend on them.

Publishing to a new, empty database fails in this container: the schema has full-text indexes,
and the SQL Server 2025 Linux image ships without Full-Text Search.

### 1. Build

```bash
dotnet build && ls -l bin/Debug/AdventureWorks2025.dacpac
```

Stop if it prints `Build FAILED`: the steps below would read the previous `.dacpac`.

### 2. Preview the change script

```bash
sqlpackage /Action:Script /SourceFile:bin/Debug/AdventureWorks2025.dacpac "${SQLPKG_TARGET[@]}" \
  /OutputPath:bin/preview.sql
grep -n -E "^(CREATE|ALTER|DROP|EXECUTE sp_rename)" bin/preview.sql   # what will change
code bin/preview.sql                                                     # full script
```

Keep the output under `bin/`: the build compiles every other `.sql` file in this folder, and a
deploy script there breaks it.

### 3. Publish

```bash
sqlpackage /Action:Publish /SourceFile:bin/Debug/AdventureWorks2025.dacpac "${SQLPKG_TARGET[@]}"
```

- Publish stops instead of losing data (dropping a column, shrinking a type). Only after reading
  the preview, add `/p:BlockOnPossibleDataLoss=False`.
- Objects deleted from `src/` are not dropped by default. To drop them, add both flags below (to
  the preview too, and read it first). The second keeps users and permissions that live outside
  the project, such as `claude_ro`:

  ```bash
  /p:DropObjectsNotInSource=True /p:DoNotDropObjectTypes="Users;Logins;RoleMembership;Permissions"
  ```

### 4. Commit

```bash
git add src && git commit -m "feat: <what changed>"
```

## Pulling changes made directly in the database

VS Code: right-click the project → **Schema Compare**, source = the database, target = the project,
then **Apply**. Review `git diff` and commit.
