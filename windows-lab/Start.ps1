param([switch]$Stock)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$envFile = Join-Path $root '.env'
$compose = Join-Path $root 'docker-compose.yml'

$env:AISOC_VERSION = 'v24.4.0'
$env:AISOC_LAKE_WRITER_ENABLED = 'true'
$env:AISOC_GRAPH_ENABLED = 'true'

& python (Join-Path $root 'scripts/ensure_env.py') --env $envFile --example (Join-Path $root '.env.example')
if ($LASTEXITCODE) { throw 'AiSOC 환경 파일 초기화가 실패했습니다.' }

$composeArgs = @('compose', '-p', 'aisoc-v24-lab', '--env-file', $envFile, '-f', $compose)
if (-not $Stock) {
    $ingest = Join-Path $root 'services/ingest'
    & docker build -f (Join-Path $ingest 'Dockerfile.v24-lab') -t aisoc-local/ingest-worker:v24.4.0-cases $ingest
    if ($LASTEXITCODE) { throw 'v24 실습용 수집기 빌드가 실패했습니다.' }
    & docker build -f (Join-Path $root 'apps/web/Dockerfile') -t aisoc-local/web:v24.4.0-cases $root
    if ($LASTEXITCODE) { throw 'v24 실습용 웹 빌드가 실패했습니다.' }
    $composeArgs += @('-f', (Join-Path $PSScriptRoot 'compose.yml'))
}

$composeArgs += @('--profile', 'full')
& docker @composeArgs up -d --wait --wait-timeout 300
if ($LASTEXITCODE) { throw 'AiSOC v24 Full 기동이 실패했습니다.' }

& docker @composeArgs exec -T api python -m app.scripts.bootstrap_admin
if ($LASTEXITCODE) { throw 'AiSOC 관리자 계정 초기화가 실패했습니다.' }
