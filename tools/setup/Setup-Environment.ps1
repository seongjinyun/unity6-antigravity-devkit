<#
.SYNOPSIS
    Unity 6 게임 개발환경 구축 메인 오케스트레이션 스크립트.
.DESCRIPTION
    1) 환경 검사 -> 2) 누락 항목 출력 -> 3) 사용자 승인 -> 4) 필요한 작업만 실행 -> 5) 검증 -> 6) 로그 저장.
    사용자 승인 없이 시스템 설정을 변경하거나 프로그램을 설치하지 않는다.
#>
[CmdletBinding()]
param(
    [string]$ConfigPath = "",
    [string]$LogDir = "",
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
if ([string]::IsNullOrWhiteSpace($ConfigPath)) { $ConfigPath = Join-Path $scriptDir "config.json" }
if ([string]::IsNullOrWhiteSpace($LogDir)) { $LogDir = Join-Path $scriptDir "..\..\logs\setup" }


if (-not (Test-Path $LogDir)) { New-Item -ItemType Directory -Path $LogDir -Force | Out-Null }
$logFile = Join-Path $LogDir "setup_$(Get-Date -Format 'yyyyMMdd_HHmmss').log"

function Write-MainLog([string]$Message, [string]$Level = "INFO") {
    $line = "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] [$Level] $Message"
    Write-Host $line
    Add-Content -Path $logFile -Value $line -Encoding UTF8
}

try {
    Write-MainLog "=== Unity 6 개발환경 자동 설정 시작 ==="
    $config = Get-Content $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json

    # 1. 환경 검사
    Write-MainLog "[1/5] PC 개발환경 점검 실행"
    $checkResults = & (Join-Path $scriptDir "Check-Environment.ps1") -ConfigPath $ConfigPath -LogDir $LogDir -PassThru

    $actionNeeded = $checkResults | Where-Object { $_.Status -in @("설치 필요", "업데이트 필요") }
    if (-not $actionNeeded -or $actionNeeded.Count -eq 0) {
        Write-MainLog "필수 설치/업데이트 대상이 없습니다."
    } else {
        Write-MainLog "[2/5] 설치/업데이트가 필요한 항목:" "WARN"
        $actionNeeded | Format-Table Item, Status, Current, Recommended -AutoSize | Out-String | Write-Host
    }

    if ($DryRun) {
        Write-MainLog "DryRun 모드로 종료합니다. 변경 사항은 적용되지 않았습니다."
        exit 0
    }

    # 2. 사용자 승인
    Write-MainLog "[3/5] 프로젝트 폴더 구성 및 Git/Unity 점검을 진행합니다."
    $confirm = Read-Host "계속 진행하시겠습니까? (Y/N)"
    if ($confirm -notin @("Y", "y")) {
        Write-MainLog "사용자가 작업을 취소했습니다." "WARN"
        exit 0
    }

    # 3. 단계 실행 (멱등)
    Write-MainLog "[4/5] 프로젝트 폴더 구성 및 환경 설정 실행"
    & (Join-Path $scriptDir "Setup-ProjectFolders.ps1") -ConfigPath $ConfigPath -LogDir $LogDir
    & (Join-Path $scriptDir "Setup-Git.ps1") -ConfigPath $ConfigPath -LogDir $LogDir -Apply
    & (Join-Path $scriptDir "Setup-UnityProject.ps1") -ConfigPath $ConfigPath -LogDir $LogDir

    # 4. 검증
    Write-MainLog "[5/5] 최종 환경 검증 실행"
    & (Join-Path $scriptDir "Verify-Environment.ps1") -ConfigPath $ConfigPath -LogDir $LogDir

    Write-MainLog "=== 모든 단계 완료 (로그: $logFile) ==="
}
catch {
    Write-MainLog "실행 중 오류 발생: $($_.Exception.Message)" "ERROR"
    Write-MainLog "스택 위치: $($_.InvocationInfo.PositionMessage)" "ERROR"
    exit 1
}
