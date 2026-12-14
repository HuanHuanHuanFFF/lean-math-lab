param(
  [Parameter(Mandatory)]
  [ValidateSet('DownloadCache', 'PlanCache', 'ExtractCache', 'Compile')]
  [string]$Action,
  [Parameter(Mandatory)]
  [ValidatePattern('^[a-z0-9-]+$')]
  [string]$Tag,
  [string[]]$Modules = @(),
  [string]$SourceFile,
  [int]$MemoryMiB = 768,
  [string]$RepositoryRoot = (Get-Location).Path
)
$ErrorActionPreference = 'Stop'
$Modules = @($Modules | ForEach-Object { $_.Split(',') } | Where-Object { $_ })
foreach ($module in $Modules) {
  if ($module -notmatch '^[A-Za-z_][A-Za-z0-9_.]*$' -or $module -in @('Mathlib','Mathlib.Tactic')) {
    throw "provide an explicit focused module: $module"
  }
}
$repoRootPath = (Resolve-Path -LiteralPath $RepositoryRoot).Path
$taskRootPath = Join-Path $repoRootPath '.tools/b699-contribution-platform-20261006'
$workspacePath = Join-Path $taskRootPath 'formal-conjectures'
$toolchainPath = Join-Path $repoRootPath '.tools/b699-lean-20261001-01a0f779/runtime/toolchain'
$env:PATH = "$toolchainPath/bin;C:/Program Files/Git/usr/bin;C:/Program Files/Git/mingw64/bin;" + $env:PATH
$env:LAKE_HOME = Join-Path $taskRootPath 'lake-home'
$env:MATHLIB_CACHE_DIR = Join-Path $taskRootPath 'cache/mathlib'
$env:TEMP = Join-Path $taskRootPath 'tmp'
$env:TMP = $env:TEMP
$env:B699_JOB_MEMORY_MB = [string]$MemoryMiB
$env:B699_RSS_LIMIT_MB = [string]$MemoryMiB
New-Item -ItemType Directory -Path $env:LAKE_HOME,$env:MATHLIB_CACHE_DIR,$env:TEMP -Force | Out-Null
# Sandbox and approved network calls use different Windows identities. These
# exceptions are process-local and apply only to this task's fixed checkouts.
$packageNames = (Get-Content -LiteralPath (Join-Path $workspacePath 'lake-manifest.json') -Raw | ConvertFrom-Json).packages.name
$safePaths = @($workspacePath,(Join-Path $taskRootPath 'contribution'),(Join-Path $taskRootPath 'contribution/conjectures'))
$safePaths += @($packageNames | ForEach-Object { Join-Path $workspacePath ".lake/packages/$_" })
$configCount = if ($env:GIT_CONFIG_COUNT) { [int]$env:GIT_CONFIG_COUNT } else { 0 }
foreach ($safePath in $safePaths) {
  [Environment]::SetEnvironmentVariable("GIT_CONFIG_KEY_$configCount",'safe.directory','Process')
  [Environment]::SetEnvironmentVariable("GIT_CONFIG_VALUE_$configCount",$safePath.Replace('\','/'),'Process')
  $configCount++
}
$env:GIT_CONFIG_COUNT = [string]$configCount
$production = git -C $workspacePath rev-parse HEAD
if ($production -ne '6a786f997e18e8f095762a2830d191b7e25e505e') { throw "source pin drift: $production" }
$manifest = Get-FileHash -LiteralPath (Join-Path $workspacePath 'lake-manifest.json') -Algorithm SHA256
if ($manifest.Hash.ToLowerInvariant() -ne 'c8ffc0d59f492007162fe54c68396e4b9f2f305fcf69210a7fbaf0b18fcd8cd9') { throw 'manifest drift' }
$logPath = Join-Path $taskRootPath "logs/$Tag.log"
$receiptPath = Join-Path $PSScriptRoot "$Tag.json"
$planPath = Join-Path $taskRootPath "cache/$Tag-plan.json"
$lakePath = Join-Path $toolchainPath 'bin/lake.exe'
$pythonPath = Join-Path $taskRootPath 'runtime/contrib-venv/Scripts/python.exe'
if (-not (Test-Path -LiteralPath $pythonPath)) { throw 'D-drive Python 3.11 runtime missing; run Sync-StaticChecker.ps1 (full CLI dependency may remain unsupported on Windows)' }
$arguments = @($lakePath,'env','lean',"--memory=$MemoryMiB",'--threads=1')
$runtimePath = Join-Path $PSScriptRoot 'RUNTIME.json'
if (Test-Path -LiteralPath $runtimePath) {
  $runtime = Get-Content -LiteralPath $runtimePath -Raw | ConvertFrom-Json
  $env:LEAN_PATH = $runtime.LEAN_PATH
  $env:LEAN_SRC_PATH = $runtime.LEAN_SRC_PATH
  $arguments = @($runtime.leanExe,"--memory=$MemoryMiB",'--threads=1')
}
switch ($Action) {
  'DownloadCache' {
    if ($Modules.Count -eq 0) { throw 'provide focused module names; broad default restore is disallowed' }
    $arguments += @('--run',(Join-Path $PSScriptRoot 'FocusedCacheGet.lean')) + $Modules
  }
  'PlanCache' {
    if ($Modules.Count -eq 0) { throw 'provide focused module names' }
    $arguments += @('--run',(Join-Path $PSScriptRoot 'CacheExtractPlan.lean'),$planPath) + $Modules
  }
  'ExtractCache' {
    $planPath = Join-Path $taskRootPath "cache/$SourceFile-plan.json"
    $arguments = @($pythonPath,(Join-Path $PSScriptRoot 'extract-cache.py'),
      (Join-Path $toolchainPath 'bin/leantar.exe'),$planPath)
  }
  'Compile' {
    if ([string]::IsNullOrEmpty($SourceFile)) { throw 'provide one independent source file' }
    $sourcePath = (Resolve-Path -LiteralPath $SourceFile).Path
    $arguments += @('--timeout=400000',$sourcePath)
  }
}
& $pythonPath (Join-Path $PSScriptRoot 'run-observed.py') $workspacePath $logPath $receiptPath @arguments
$exitStatus = $LASTEXITCODE
Get-Content -LiteralPath $logPath -Tail 10
exit $exitStatus
