<#
.SYNOPSIS
    Unity 6 프로젝트 기본 폴더 구조를 멱등적으로 생성한다.
.DESCRIPTION
    기존 파일이나 설정을 삭제하거나 덮어쓰지 않고, 누락된 폴더만 생성한다.
#>
[CmdletBinding()]
param(
    [string]$ConfigPath = "",
    [string]$LogDir = ""
)

$ErrorActionPreference = "Stop"

$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
if ([string]::IsNullOrWhiteSpace($ConfigPath)) { $ConfigPath = Join-Path $scriptDir "config.json" }
if ([string]::IsNullOrWhiteSpace($LogDir)) { $LogDir = Join-Path $scriptDir "..\..\logs\setup" }


if (-not (Test-Path $LogDir)) { New-Item -ItemType Directory -Path $LogDir -Force | Out-Null }
$logFile = Join-Path $LogDir "folders_$(Get-Date -Format 'yyyyMMdd_HHmmss').log"

function Write-StepLog([string]$Message) {
    $line = "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] $Message"
    Write-Host $line
    Add-Content -Path $logFile -Value $line -Encoding UTF8
}

$config = Get-Content $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
$repoRoot = (Resolve-Path (Join-Path $scriptDir "..\..")).Path
$projectName = $config.project.name

$folders = @(
    "$projectName/Assets/_Project/Art",
    "$projectName/Assets/_Project/Audio",
    "$projectName/Assets/_Project/Materials",
    "$projectName/Assets/_Project/Models",
    "$projectName/Assets/_Project/Prefabs",
    "$projectName/Assets/_Project/Scenes",
    "$projectName/Assets/_Project/Scripts",
    "$projectName/Assets/_Project/Settings",
    "$projectName/Assets/_Project/Shaders",
    "$projectName/Assets/_Project/UI",
    "$projectName/Assets/_Project/VFX",
    "$projectName/Assets/ThirdParty",
    "$projectName/Assets/Plugins",
    "$projectName/Packages",
    "$projectName/ProjectSettings",
    "docs",
    "tools/setup",
    "logs/setup"
)

Write-StepLog "=== Unity 프로젝트 기본 폴더 구성 시작 ==="
$created = 0
foreach ($rel in $folders) {
    $full = Join-Path $repoRoot $rel
    if (-not (Test-Path $full)) {
        New-Item -ItemType Directory -Path $full -Force | Out-Null
        Write-StepLog "생성됨: $rel"
        $created++
    } else {
        Write-StepLog "유지됨(이미 존재): $rel"
    }
}
Write-StepLog "완료: 신규 생성 ${created}개 / 전체 $($folders.Count)개 확인"
