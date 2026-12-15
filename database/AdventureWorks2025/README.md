# AdventureWorks2025 database project

SDK-style SQL project (`Microsoft.Build.Sql`) holding the schema of the `AdventureWorks2025`
database in the `mssql-learn` container. `src/` was generated with `sqlpackage /Action:Extract`
(one file per object, grouped by schema and object type). The `claude_ro` login/user was left out:
it belongs to the environment, not the schema.

Open in VS Code: the **Database Projects** view (SQL Database Projects extension) picks up
`AdventureWorks2025.sqlproj`. Right-click it for Build, Publish and Schema Compare.

## Build

```bash
DOTNET_ROLL_FORWARD=Major dotnet build    # -> bin/Debug/AdventureWorks2025.dacpac
```

`DOTNET_ROLL_FORWARD=Major` is only needed when no .NET 10 runtime is installed (sqlpackage and the build tasks target .NET 10).

## Publish

Publish to a scratch database so the lessons' AdventureWorks2025 stays untouched:

```bash
set -a; . ../../docker/.env; set +a
DOTNET_ROLL_FORWARD=Major sqlpackage /Action:Publish \
  /SourceFile:bin/Debug/AdventureWorks2025.dacpac \
  /TargetServerName:localhost,1433 /TargetUser:sa /TargetPassword:"$SA_PASSWORD" \
  /TargetTrustServerCertificate:True /TargetDatabaseName:AW_DbProject
```

Use `/Action:DeployReport` or `/Action:Script` (with `/OutputPath:`) instead of `Publish` to see what would change without applying it.

Install sqlpackage once with `dotnet tool install -g microsoft.sqlpackage`.
