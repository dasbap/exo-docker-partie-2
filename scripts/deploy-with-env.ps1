<#
PowerShell helper to generate `stack.yml` from `stack.yml.template` by substituting environment variables.
Usage:
    .\scripts\deploy-with-env.ps1            # prompts for values or reads .env
    .\scripts\deploy-with-env.ps1 -BuildAndPush  # also builds and pushes image using push-image.ps1

It reads `.env` if present (KEY=VALUE per line), otherwise prompts with sensible defaults.
#>

param(
    [switch]$BuildAndPush
)

function Read-DotEnv {
    param([string]$Path)
    $map = @{}
    if (Test-Path $Path) {
        Get-Content $Path | ForEach-Object {
            if ($_ -and -not ($_ -match '^\s*#')) {
                $parts = $_ -split '=',2
                if ($parts.Length -eq 2) {
                    $k = $parts[0].Trim()
                    $v = $parts[1].Trim()
                    $map[$k] = $v
                }
            }
        }
    }
    return $map
}

$cwd = Get-Location
$envMap = Read-DotEnv -Path (Join-Path $cwd '.env')

function PromptOrDefault($key, $default) {
    if ($envMap.ContainsKey($key)) { return $envMap[$key] }
    $val = Read-Host "$key [$default]"
    if ([string]::IsNullOrWhiteSpace($val)) { return $default }
    return $val
}

$DB_HOST = PromptOrDefault 'DB_HOST' 'db'
$DB_USER = PromptOrDefault 'DB_USER' 'root'
$DB_PASSWORD = PromptOrDefault 'DB_PASSWORD' 'example'
$DB_NAME = PromptOrDefault 'DB_NAME' 'counterdb'

$templatePath = Join-Path $cwd 'stack.yml.template'
if (-not (Test-Path $templatePath)) { Write-Error "Missing stack.yml.template"; exit 1 }

$template = Get-Content $templatePath -Raw

$stack = $template -replace '\$\{DB_HOST\}', [Regex]::Escape($DB_HOST)
$stack = $stack -replace '\$\{DB_USER\}', [Regex]::Escape($DB_USER)
$stack = $stack -replace '\$\{DB_PASSWORD\}', [Regex]::Escape($DB_PASSWORD)
$stack = $stack -replace '\$\{DB_NAME\}', [Regex]::Escape($DB_NAME)

$outPath = Join-Path $cwd 'stack.yml'
Set-Content -Path $outPath -Value $stack -Encoding UTF8
Write-Host "Generated $outPath with provided variables." -ForegroundColor Green

if ($BuildAndPush) {
    $dhUser = Read-Host 'DockerHub username (leave empty to skip push)'
    if (-not [string]::IsNullOrWhiteSpace($dhUser)) {
        Write-Host 'Running push-image.ps1 to build and push image...' -ForegroundColor Cyan
        & .\push-image.ps1 -DockerHubUser $dhUser
    } else {
        Write-Host 'Skipped build/push (no DockerHub user provided)'
    }
}

Write-Host "Next: deploy the stack on your Swarm manager with:" -ForegroundColor Yellow
Write-Host "  docker stack deploy -c stack.yml appstack" -ForegroundColor White
