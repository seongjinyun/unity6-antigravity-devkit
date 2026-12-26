<#
.SYNOPSIS
    현재 Windows PC의 Unity 6 게임 개발환경 상태를 점검한다.
.DESCRIPTION
    하드웨어, Unity Hub/Editor/CLI, Git/Git LFS, .NET SDK, 프로젝트 경로 및 Antigravity 설정을 검사하고
    상태(정상 / 설치 필요 / 업데이트 필요 / 확인 필요 / 지원하지 않음)와 로그를 출력한다.
#>
[CmdletBinding()]
param(
    [string]$ConfigPath = "",
    [string]$LogDir = "",
    [switch]$PassThru
)

$ErrorActionPreference = "Continue"

$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
if ([string]::IsNullOrWhiteSpace($ConfigPath)) { $ConfigPath = Join-Path $scriptDir "config.json" }
if ([string]::IsNullOrWhiteSpace($LogDir)) { $LogDir = Join-Path $scriptDir "..\..\logs\setup" }


function Write-CheckLog {
    param([string]$Message, [string]$Level = "INFO")
    $ts = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $line = "[$ts] [$Level] $Message"
    Write-Host $line
    if ($script:LogFile) {
        Add-Content -Path $script:LogFile -Value $line -Encoding UTF8
    }
}

function Add-Result {
    param(
        [System.Collections.Generic.List[object]]$List,
        [string]$Item,
        [string]$Status,
        [string]$Current,
        [string]$Recommended,
        [string]$Note = ""
    )
    $List.Add([PSCustomObject]@{
        Item        = $Item
        Status      = $Status
        Current     = $Current
        Recommended = $Recommended
        Note        = $Note
    })
}

# 로그 초기화
if (-not (Test-Path $LogDir)) {
    New-Item -ItemType Directory -Path $LogDir -Force | Out-Null
}
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$script:LogFile = Join-Path $LogDir "check_$timestamp.log"

if (-not (Test-Path $ConfigPath)) {
    Write-CheckLog "설정 파일을 찾을 수 없습니다: $ConfigPath" "ERROR"
    exit 1
}

$config = Get-Content $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
$results = New-Object 'System.Collections.Generic.List[object]'
$repoRoot = (Resolve-Path (Join-Path $scriptDir "..\..")).Path

Write-CheckLog "=== Unity 6 개발환경 점검 시작 (Target: Unity $($config.unity.version) LTS) ==="

# 1. OS 확인
if ($IsWindows -or $env:OS -eq "Windows_NT") {
    $os = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
    $osCaption = if ($os) { "$($os.Caption) ($($os.Version))" } else { [Environment]::OSVersion.VersionString }
    Add-Result $results "Windows OS" "정상" $osCaption "Windows 10/11 64-bit"
} else {
    Add-Result $results "OS" "지원하지 않음" ([Environment]::OSVersion.Platform.ToString()) "Windows 10/11" "이 스크립트는 Windows 전용입니다."
}

# 2. CPU / RAM / GPU / 드라이버
if ($IsWindows -or $env:OS -eq "Windows_NT") {
    $cpu = Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue | Select-Object -First 1
    Add-Result $results "CPU" "정상" ($cpu.Name.Trim()) $config.hardwareBaseline.cpu

    $cs = Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue
    $ramGB = if ($cs) { [math]::Round($cs.TotalPhysicalMemory / 1GB, 1) } else { 0 }
    $ramStatus = if ($ramGB -ge $config.hardwareBaseline.ramGB) { "정상" } else { "확인 필요" }
    Add-Result $results "RAM" $ramStatus "${ramGB} GB" "$($config.hardwareBaseline.ramGB) GB 이상"

    $gpu = Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue |
        Sort-Object AdapterRAM -Descending | Select-Object -First 1
    if ($gpu) {
        Add-Result $results "GPU" "정상" $gpu.Name $config.hardwareBaseline.gpu
        Add-Result $results "GPU 드라이버" "확인 필요" $gpu.DriverVersion "최신 안정 버전 권장" "Game Ready/Studio 드라이버 확인"
    } else {
        Add-Result $results "GPU" "확인 필요" "감지되지 않음" $config.hardwareBaseline.gpu
    }

    $driveLetter = (Split-Path $repoRoot -Qualifier).TrimEnd(':')
    $drive = Get-PSDrive -Name $driveLetter -ErrorAction SilentlyContinue
    if ($drive) {
        $freeGB = [math]::Round($drive.Free / 1GB, 1)
        $diskStatus = if ($freeGB -ge $config.hardwareBaseline.minFreeDiskGB) { "정상" } else { "확인 필요" }
        Add-Result $results "디스크 여유 공간 ($driveLetter`:)" $diskStatus "${freeGB} GB" "$($config.hardwareBaseline.minFreeDiskGB) GB 이상"
    }
}

# 3. Unity Hub & Unity CLI & Editor
$hubPaths = @(
    "C:\Program Files\Unity Hub\Unity Hub.exe",
    "$env:LOCALAPPDATA\Programs\Unity Hub\Unity Hub.exe"
)
$hubExe = $hubPaths | Where-Object { Test-Path $_ } | Select-Object -First 1
if ($hubExe) {
    Add-Result $results "Unity Hub" "정상" $hubExe "설치됨"
} else {
    Add-Result $results "Unity Hub" "설치 필요" "미설치" "Unity Hub 최신 버전" "winget 또는 unity.com 공식 설치"
}

$unityCli = Get-Command unity -ErrorAction SilentlyContinue
if ($unityCli) {
    Add-Result $results "Unity CLI" "정상" $unityCli.Source "설치됨" "Unity Hub 4.0+ 공식 CLI"
} else {
    Add-Result $results "Unity CLI" "확인 필요" "미설치" "Unity CLI (권장)" "Unity Hub 설치 시 자동 설치 또는 공식 스크립트"
}

$editorRoot = "C:\Program Files\Unity\Hub\Editor"
$installedEditors = @()
if (Test-Path $editorRoot) {
    $installedEditors = Get-ChildItem $editorRoot -Directory -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name
}
$targetVersion = $config.unity.version
$matchingEditor = $installedEditors | Where-Object { $_ -like "$targetVersion*" } | Select-Object -First 1
if ($matchingEditor) {
    Add-Result $results "Unity Editor" "정상" $matchingEditor "$targetVersion LTS"
} elseif ($installedEditors.Count -gt 0) {
    Add-Result $results "Unity Editor" "업데이트 필요" ($installedEditors -join ", ") "$targetVersion LTS"
} else {
    Add-Result $results "Unity Editor" "설치 필요" "미설치" "$targetVersion LTS"
}

# 4. Git & Git LFS
$gitCmd = Get-Command git -ErrorAction SilentlyContinue
if ($gitCmd) {
    $gitVer = (git --version) -replace "git version ", ""
    Add-Result $results "Git" "정상" $gitVer "최신 안정 버전"
} else {
    Add-Result $results "Git" "설치 필요" "미설치" "Git for Windows"
}

$gitLfsCmd = Get-Command git-lfs -ErrorAction SilentlyContinue
if ($gitLfsCmd) {
    $lfsVer = (git lfs version 2>&1) | Select-Object -First 1
    Add-Result $results "Git LFS" "정상" $lfsVer "설치됨"
} else {
    Add-Result $results "Git LFS" "설치 필요" "미설치" "Git LFS"
}

# 5. .NET SDK
$dotnetCmd = Get-Command dotnet -ErrorAction SilentlyContinue
if ($dotnetCmd) {
    $dotnetVer = (dotnet --version 2>&1) | Select-Object -First 1
    Add-Result $results ".NET SDK" "정상" $dotnetVer ".NET 8 LTS 이상"
} else {
    Add-Result $results ".NET SDK" "설치 필요" "미설치" ".NET 8 SDK 이상" "C# IDE 및 정적 분석 권장"
}

# 6. Unity 프로젝트 경로 & Antigravity 설정
$projectPath = Join-Path $repoRoot ($config.project.path -replace '^\.[\\/]', '')
if (Test-Path $projectPath) {
    Add-Result $results "Unity 프로젝트 경로" "정상" $projectPath "존재함"
} else {
    Add-Result $results "Unity 프로젝트 경로" "설치 필요" "미생성" $projectPath "Setup-ProjectFolders.ps1 실행 필요"
}

$skillsDir = Join-Path $repoRoot ".agent\skills"
if (Test-Path $skillsDir) {
    $skillCount = (Get-ChildItem $skillsDir -Directory -ErrorAction SilentlyContinue).Count
    Add-Result $results "Antigravity Unity Skills" "정상" "${skillCount}개 확인" "5개"
} else {
    Add-Result $results "Antigravity Unity Skills" "확인 필요" "미확인" "5개 (.agent/skills)"
}

# 출력 및 로그 저장
Write-Host ""
$results | Format-Table -AutoSize | Out-String | ForEach-Object {
    Write-Host $_
    Add-Content -Path $script:LogFile -Value $_ -Encoding UTF8
}
Write-CheckLog "로그 저장 완료: $script:LogFile"

if ($PassThru) {
    return $results
}
