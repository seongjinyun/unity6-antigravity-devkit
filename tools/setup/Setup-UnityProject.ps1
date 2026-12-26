<#
.SYNOPSIS
    Unity Hub / Unity CLI / Unity 6 LTS Editor 및 URP 프로젝트 구성을 점검·안내한다.
.DESCRIPTION
    Unity Hub 4.0+ 공식 Unity CLI (`unity install lts` 등)를 우선 확인하고,
    사용자 승인(-Apply) 없이 프로그램 설치나 프로젝트 덮어쓰기를 수행하지 않는다.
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
$logFile = Join-Path $LogDir "unity_$(Get-Date -Format 'yyyyMMdd_HHmmss').log"

function Write-StepLog([string]$Message, [string]$Level = "INFO") {
    $line = "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] [$Level] $Message"
    Write-Host $line
    Add-Content -Path $logFile -Value $line -Encoding UTF8
}

$config = Get-Content $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
$repoRoot = (Resolve-Path (Join-Path $scriptDir "..\..")).Path
$projectPath = Join-Path $repoRoot ($config.project.path -replace '^\.[\\/]', '')
$targetVer = $config.unity.version

Write-StepLog "=== Unity $targetVer LTS 프로젝트 환경 점검 ==="

# 1. Unity Hub 확인
$hubExe = @(
    "C:\Program Files\Unity Hub\Unity Hub.exe",
    "$env:LOCALAPPDATA\Programs\Unity Hub\Unity Hub.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1

if ($hubExe) {
    Write-StepLog "Unity Hub 확인됨: $hubExe"
} else {
    Write-StepLog "Unity Hub 미설치. 공식 설치: winget install --id $($config.tools.unityHubWingetId) -e" "WARN"
}

# 2. Unity CLI 확인 (Unity Hub 4.0+ 권장 공식 CLI)
$unityCli = Get-Command unity -ErrorAction SilentlyContinue
if ($unityCli) {
    Write-StepLog "Unity CLI 확인됨: $($unityCli.Source)"
    if ($Apply) {
        Write-StepLog "Unity $targetVer LTS 설치 명령 확인: unity install $targetVer"
        Write-StepLog "실제 설치는 네트워크/라이선스 동의가 필요하므로 사용자 확인 후 실행하세요."
    }
} else {
    Write-StepLog "Unity CLI 미설치. 공식 문서(https://docs.unity.com/en-us/unity-cli/use-unity-cli)를 참고해 설치하세요." "WARN"
}

# 3. Unity Editor 설치 확인
$editorRoot = "C:\Program Files\Unity\Hub\Editor"
$matchingEditor = $null
if (Test-Path $editorRoot) {
    $matchingEditor = Get-ChildItem $editorRoot -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -like "$targetVer*" } | Select-Object -First 1
}

if ($matchingEditor) {
    Write-StepLog "Unity Editor 확인됨: $($matchingEditor.FullName)"
} else {
    Write-StepLog "권장 Unity Editor ($targetVer LTS) 미설치." "WARN"
}

# 4. 프로젝트 폴더 & ProjectVersion.txt 확인
$projectVerFile = Join-Path $projectPath "ProjectSettings\ProjectVersion.txt"
if (Test-Path $projectVerFile) {
    $verText = (Get-Content $projectVerFile -TotalCount 2) -join " | "
    Write-StepLog "기존 Unity 프로젝트 확인됨: $verText"
} else {
    Write-StepLog "Unity 프로젝트가 아직 초기화되지 않았습니다: $projectPath" "INFO"
    Write-StepLog "Unity Hub에서 '3D (URP)' 템플릿으로 $projectPath 경로에 생성하거나 프로젝트 연결을 진행하세요." "INFO"
}

Write-StepLog "=== Unity 프로젝트 환경 점검 완료 ==="
