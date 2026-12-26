<#
.SYNOPSIS
    Git 및 Git LFS 설정과 Unity용 .gitignore를 점검/구성한다.
.DESCRIPTION
    기존 Git 사용자 설정을 임의로 변경하지 않으며, 누락된 항목만 안내하거나 승인 후 적용한다.
#>
[CmdletBinding()]
param(
    [string]$ConfigPath = "",
    [string]$LogDir = "",
    [switch]$Apply
)

$ErrorActionPreference = "Continue"

$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
if ([string]::IsNullOrWhiteSpace($ConfigPath)) { $ConfigPath = Join-Path $scriptDir "config.json" }
if ([string]::IsNullOrWhiteSpace($LogDir)) { $LogDir = Join-Path $scriptDir "..\..\logs\setup" }


if (-not (Test-Path $LogDir)) { New-Item -ItemType Directory -Path $LogDir -Force | Out-Null }
$logFile = Join-Path $LogDir "git_$(Get-Date -Format 'yyyyMMdd_HHmmss').log"

function Write-StepLog([string]$Message, [string]$Level = "INFO") {
    $line = "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] [$Level] $Message"
    Write-Host $line
    Add-Content -Path $logFile -Value $line -Encoding UTF8
}

$config = Get-Content $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
$repoRoot = (Resolve-Path (Join-Path $scriptDir "..\..")).Path

Write-StepLog "=== Git 및 Git LFS 점검 시작 ==="

$gitCmd = Get-Command git -ErrorAction SilentlyContinue
if (-not $gitCmd) {
    Write-StepLog "Git이 설치되어 있지 않습니다. winget install --id $($config.tools.gitWingetId) -e 로 설치하세요." "WARN"
    exit 0
}

Write-StepLog "Git 버전: $(git --version)"

# Git 사용자 설정 확인 (기존 값 변경 금지)
$userName = git config --global user.name
$userEmail = git config --global user.email
Write-StepLog "user.name: $(if ($userName) { $userName } else { '미설정 (직접 설정 필요)' })"
Write-StepLog "user.email: $(if ($userEmail) { $userEmail } else { '미설정 (직접 설정 필요)' })"

# Git LFS 확인
$gitLfsCmd = Get-Command git-lfs -ErrorAction SilentlyContinue
if (-not $gitLfsCmd) {
    Write-StepLog "Git LFS가 설치되어 있지 않습니다. winget install --id $($config.tools.gitLfsWingetId) -e 로 설치하세요." "WARN"
} else {
    Write-StepLog "Git LFS 버전: $(git lfs version)"
    if ($Apply -and $config.git.useLFS) {
        git lfs install --local | Out-Null
        Write-StepLog "로컬 저장소에 Git LFS를 초기화했습니다."
    }
}

# Unity용 .gitignore 확인
$gitignorePath = Join-Path $repoRoot ".gitignore"
if (Test-Path $gitignorePath) {
    Write-StepLog ".gitignore 존재함(유지): $gitignorePath"
} else {
    Write-StepLog ".gitignore 없음: 저장소 루트에 Unity용 .gitignore가 필요합니다." "WARN"
}

Write-StepLog "=== Git 점검 완료 ==="
