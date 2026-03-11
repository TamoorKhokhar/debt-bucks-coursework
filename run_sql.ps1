<#
.SYNOPSIS
  Run the project's SQL files in order to create and populate the SQLite database.

.DESCRIPTION
  This script runs `sql/schema.sql`, `sql/seed_data.sql`, `sql/crud_operations.sql`,
  and `sql/analytics_queries.sql` against `debt_management.db` in the repository root.

.PARAMETER Force
  If specified, remove any existing `debt_management.db` before running.

.EXAMPLE
  PowerShell -ExecutionPolicy Bypass -File .\run_sql.ps1 -Force
#>

[CmdletBinding()]
param(
    [switch]$Force
)

function Write-Info($msg){ Write-Host "[INFO] $msg" -ForegroundColor Cyan }
function Write-ErrorExit($msg){ Write-Host "[ERROR] $msg" -ForegroundColor Red; exit 1 }

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$dbPath = Join-Path $scriptDir 'debt_management.db'

Write-Info "Repository root: $scriptDir"

# Check sqlite3 is available
$sqliteCmd = Get-Command sqlite3 -ErrorAction SilentlyContinue
if (-not $sqliteCmd) {
    Write-Host ''
    Write-ErrorExit "`nSQLite3 executable not found in PATH. Install SQLite or DB Browser for SQLite and ensure `sqlite3` is on your PATH.`n
    Suggested installers:
      - winget install -e --id SQLite.SQLite
      - choco install sqlite
      - https://sqlitebrowser.org/ (GUI)
    "
}

if (Test-Path $dbPath) {
    if ($Force) {
        Write-Info "Removing existing database at $dbPath"
        Remove-Item $dbPath -Force
    } else {
        Write-Info "Using existing database at $dbPath (use -Force to recreate)"
    }
}

$files = @(
    'sql\schema.sql',
    'sql\seed_data.sql',
    'sql\crud_operations.sql',
    'sql\analytics_queries.sql'
)

foreach ($rel in $files) {
    $file = Join-Path $scriptDir $rel
    if (-not (Test-Path $file)) { Write-ErrorExit "SQL file not found: $file" }
    Write-Info "Executing $rel -> $dbPath"
    try {
        Get-Content $file -Raw | & sqlite3 $dbPath
    } catch {
        Write-ErrorExit "Failed executing $rel : $_"
    }
}

Write-Info "All SQL files executed. Running verification queries..."

$verify = @"
SELECT 'Total Debtors' AS metric, COUNT(*) AS value FROM Debtor;
SELECT 'Total Debts' AS metric, COUNT(*) AS value FROM Debt;
SELECT 'Active Debts' AS metric, COUNT(*) AS value FROM Debt WHERE status = 'active';
SELECT 'Sample Debtor' AS metric, first_name || ' ' || last_name AS value FROM Debtor LIMIT 1;
"@

try {
    & sqlite3 $dbPath $verify | ForEach-Object { Write-Host "$_" }
} catch {
    Write-ErrorExit "Verification queries failed: $_"
}

Write-Info "Done. Open $dbPath in DB Browser for SQLite or use the sqlite3 shell to inspect data."