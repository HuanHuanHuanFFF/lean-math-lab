[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../../../../..')).Path
$old = Join-Path $PSScriptRoot '../20261122-radical-height-5da01c5a/lean'
$cache = Join-Path $repo ('.tools/tmp/jsp031-open-' + [guid]::NewGuid().ToString('N'))
$originalSearch = $env:LEAN_PATH
$originalThreads = $env:LEAN_NUM_THREADS
Push-Location $repo
try {
  New-Item -ItemType Directory -Path $cache | Out-Null
  $env:LEAN_PATH = $cache
  $env:LEAN_NUM_THREADS = '1'
  $independent = Join-Path $PSScriptRoot 'experiments/independent/WeightedFrey.lean'
  & python scripts/check-lean-policy.py --roots (Join-Path $PSScriptRoot 'lean') (Split-Path -Parent $independent)
  if ($LASTEXITCODE) { throw 'Source policy failed' }
  $lake = Join-Path $repo 'scripts/lake.ps1'
  & $lake -LakeArgs @('env','lean','--version')
  if ($LASTEXITCODE) { throw 'Compiler version check failed' }
  $inputs = @(
    (Join-Path $old 'RadicalHeight.lean'),
    (Join-Path $old 'PowerValues.lean'),
    (Join-Path $old 'Consumers.lean')
  )
  foreach ($unit in @('SignatureReduction','BoundedPrimeSupport','MinimalSignatures','ReducedTarget','Audit')) {
    $inputs += Join-Path $PSScriptRoot "lean/$unit.lean"
  }
  $inputs += $independent
  foreach ($inputFile in $inputs) {
    $unit = [IO.Path]::GetFileNameWithoutExtension($inputFile)
    $hash = (Get-FileHash $inputFile -Algorithm SHA256).Hash
    & $lake -LakeArgs @('env','lean','-o',(Join-Path $cache "$unit.olean"),$inputFile)
    if ($LASTEXITCODE) { throw "$unit failed" }
    Write-Output "PASS $unit SHA256 $hash"
  }
} finally {
  $env:LEAN_PATH = $originalSearch
  $env:LEAN_NUM_THREADS = $originalThreads
  Pop-Location
}
