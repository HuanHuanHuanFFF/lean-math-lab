[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../../../../..')).Path
$source = Join-Path $PSScriptRoot 'lean'
$cache = Join-Path $repo ('.tools/tmp/jsp031-' + [guid]::NewGuid().ToString('N'))
$originalSearch = $env:LEAN_PATH
Push-Location $repo
try {
  New-Item -ItemType Directory -Path $cache | Out-Null
  $env:LEAN_PATH = $cache
  & python scripts/check-lean-policy.py --roots $source
  if ($LASTEXITCODE) { throw 'Source policy failed' }
  $lake = Join-Path $repo 'scripts/lake.ps1'
  & $lake -LakeArgs @('env', 'lean', '--version')
  if ($LASTEXITCODE) { throw 'Compiler version check failed' }
  foreach ($unit in @('RadicalHeight', 'PowerValues', 'Consumers', 'SourceCheck', 'Audit')) {
    $inputFile = Join-Path $source "$unit.lean"
    $object = Join-Path $cache "$unit.olean"
    $hash = (Get-FileHash $inputFile -Algorithm SHA256).Hash
    & $lake -LakeArgs @('env', 'lean', '-o', $object, $inputFile)
    if ($LASTEXITCODE) { throw "$unit failed" }
    Write-Output "PASS $unit SHA256 $hash"
  }
} finally {
  $env:LEAN_PATH = $originalSearch
  Pop-Location
}
