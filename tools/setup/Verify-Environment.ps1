<#
.SYNOPSIS
    Unity 6 개발환경 구성 결과를 검증하고 실패 원인 및 해결 방법을 표시한다.
#>
[CmdletBinding()]
param(
    [string]$ConfigPath = "",
    [string]$LogDir = ""
)

$ErrorActionPreference = "Continue"

$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
if ([string]::IsNullOrWhiteSpace($ConfigPath)) { $ConfigPath = Join-Path $scriptDir "config.json" }
if ([string]::IsNullOrWhiteSpace($LogDir)) { $LogDir = Join-Path $scriptDir "..\..\logs\setup" }


if (-not (Test-Path $LogDir)) { New-Item -ItemType Directory -Path $LogDir -Force | Out-Null }
$logFile = Join-Path $LogDir "verify_$(Get-Date -Format 'yyyyMMdd_HHmmss').log"

function Write-VerifyLog([string]$Message, [string]$Level = "INFO") {
    $line = "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] [$Level] $Message"
    Write-Host $line
    Add-Content -Path $logFile -Value $line -Encoding UTF8
}

$config = Get-Content $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
$repoRoot = (Resolve-Path (Join-Path $scriptDir "..\..")).Path
$projectPath = Join-Path $repoRoot ($config.project.path -replace '^\.[\\/]', '')

$checks = New-Object 'System.Collections.Generic.List[object]'
function Add-Verify([string]$Name, [bool]$Passed, [string]$FixHint = "") {
    $checks.Add([PSCustomObject]@{
        Check  = $Name
        Result = if ($Passed) { "PASS" } else { "FAIL" }
        Hint   = if ($Passed) { "-" } else { $FixHint }
    })
}

# 1. 폴더 구조 검증
$requiredDirs = @(
    "Assets/_Project/Art",
    "Assets/_Project/Audio",
    "Assets/_Project/Materials",
    "Assets/_Project/Models",
    "Assets/_Project/Prefabs",
    "Assets/_Project/Scenes",
    "Assets/_Project/Scripts",
    "Assets/_Project/Settings",
    "Assets/_Project/Shaders",
    "Assets/_Project/UI",
    "Assets/_Project/VFX",
    "Assets/ThirdParty",
    "Assets/Plugins",
    "Packages",
    "ProjectSettings"
)
$missingDirs = $requiredDirs | Where-Object { -not (Test-Path (Join-Path $projectPath $_)) }
Add-Verify "Unity 프로젝트 폴더 구조" ($missingDirs.Count -eq 0) "Setup-ProjectFolders.ps1 실행"

# 2. 필수 문서 검증
$requiredDocs = @("ART_DIRECTION.md", "ASSET_INVENTORY.md", "ASSET_LICENSES.md", "VISUAL_QA.md")
$missingDocs = $requiredDocs | Where-Object { -not (Test-Path (Join-Path $repoRoot "docs\$_")) }
Add-Verify "에셋/아트 관리 문서 (4종)" ($missingDocs.Count -eq 0) "docs/ 누락 문서 복구 필요"

# 3. Unity Skills 검증
$requiredSkills = @("game-art-director", "asset-researcher", "unity-asset-integrator", "level-designer", "visual-qa")
$missingSkills = $requiredSkills | Where-Object { -not (Test-Path (Join-Path $repoRoot ".agent\skills\$_\SKILL.md")) }
Add-Verify "Antigravity Unity Skills (5종)" ($missingSkills.Count -eq 0) ".agent/skills/ 누락 스킬 확인"

# 4. Git / Git LFS
Add-Verify "Git 설치" ([bool](Get-Command git -ErrorAction SilentlyContinue)) "winget install --id Git.Git -e"
Add-Verify "Git LFS 설치" ([bool](Get-Command git-lfs -ErrorAction SilentlyContinue)) "winget install --id GitHub.GitLFS -e"
Add-Verify ".gitignore 존재" (Test-Path (Join-Path $repoRoot ".gitignore")) "저장소 루트에 Unity .gitignore 생성"

# 5. Unity Hub / Editor / .NET
$hubFound = @("C:\Program Files\Unity Hub\Unity Hub.exe", "$env:LOCALAPPDATA\Programs\Unity Hub\Unity Hub.exe") |
    Where-Object { Test-Path $_ } | Select-Object -First 1
Add-Verify "Unity Hub 설치" ([bool]$hubFound) "winget install --id Unity.UnityHub -e"
Add-Verify ".NET SDK 설치" ([bool](Get-Command dotnet -ErrorAction SilentlyContinue)) "winget install --id Microsoft.DotNet.SDK.8 -e"

# 6. URP 설정 확인
$manifestPath = Join-Path $projectPath "Packages\manifest.json"
$hasUrp = (Test-Path $manifestPath) -and ((Get-Content $manifestPath -Raw) -match "render-pipelines\.universal")
Add-Verify "URP 패키지(manifest.json)" $hasUrp "Unity Hub에서 URP 3D 템플릿으로 프로젝트 초기화 필요"

Write-Host ""
$checks | Format-Table -AutoSize | Out-String | ForEach-Object {
    Write-Host $_
    Add-Content -Path $logFile -Value $_ -Encoding UTF8
}

$failCount = ($checks | Where-Object { $_.Result -eq "FAIL" }).Count
Write-VerifyLog "검증 완료: FAIL ${failCount}건 (로그: $logFile)"
