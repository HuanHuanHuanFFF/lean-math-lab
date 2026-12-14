param([string]$RepositoryRoot = (Get-Location).Path)
$ErrorActionPreference = 'Stop'
$taskRootPath = Join-Path (Resolve-Path -LiteralPath $RepositoryRoot).Path '.tools/b699-contribution-platform-20261006'
$env:UV_CACHE_DIR = Join-Path $taskRootPath 'cache/uv'
$env:UV_PYTHON_INSTALL_DIR = Join-Path $taskRootPath 'runtime/python'
$env:UV_PROJECT_ENVIRONMENT = Join-Path $taskRootPath 'runtime/contrib-venv'
$env:UV_CONCURRENT_DOWNLOADS = '1'
$env:UV_CONCURRENT_BUILDS = '1'
$env:UV_CONCURRENT_INSTALLS = '1'
$env:TEMP = Join-Path $taskRootPath 'tmp'
$env:TMP = $env:TEMP
$logPath = Join-Path $taskRootPath 'logs/uv-static-sync-retry.log'
uv sync --directory (Join-Path $taskRootPath 'contribution') --frozen --no-dev --no-editable --python 3.11 --managed-python --no-build-package bittensor-core --no-build-package cryptography --no-build-package cffi *> $logPath
$exitStatus = $LASTEXITCODE
Get-Content -LiteralPath $logPath -Tail 16
exit $exitStatus
