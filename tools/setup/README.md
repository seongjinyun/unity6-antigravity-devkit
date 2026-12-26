# Windows Unity 6 개발환경 자동화 스크립트

이 폴더의 스크립트는 Windows 10/11 환경에서 Unity 6 LTS(기준: `6000.7`) 게임 개발환경을 안전하게 점검·구성·검증하기 위한 PowerShell 도구입니다.

## 실행 방법

```powershell
# 1. 현재 PC 환경만 점검 (변경 없음)
.\tools\setup\Check-Environment.ps1

# 2. 드라이런으로 설치/변경 대상 확인
.\tools\setup\Setup-Environment.ps1 -DryRun

# 3. 사용자 승인 후 환경 구성 실행
.\tools\setup\Setup-Environment.ps1

# 4. 최종 결과 검증
.\tools\setup\Verify-Environment.ps1
```

## 스크립트 구성

| 파일 | 역할 |
|---|---|
| `Check-Environment.ps1` | OS, CPU, RAM, GPU, 디스크, Unity Hub/CLI/Editor, Git/LFS, .NET SDK, 프로젝트 경로 및 Antigravity Skills 점검 |
| `Setup-Environment.ps1` | 점검 → 대상 출력 → 사용자 승인 → 단계 실행 → 검증 → 로그 저장 메인 스크립트 |
| `Setup-UnityProject.ps1` | Unity Hub, Unity CLI(Hub 4.0+ 공식), Unity 6 LTS Editor 및 URP 프로젝트 상태 확인 |
| `Setup-Git.ps1` | Git/Git LFS 및 `.gitignore` 확인 (기존 Git 사용자 설정 미변경) |
| `Setup-ProjectFolders.ps1` | `UnityGame/Assets/_Project/...` 기본 폴더를 멱등적으로 생성 |
| `Verify-Environment.ps1` | 폴더/문서/Skills/Git/Unity/URP 상태 검증 및 해결 방법 안내 |
| `config.json` | 버전·경로·성능·하드웨어 기준 설정 파일 |

## `config.json` 항목 설명

- `unity.version`: 목표 Unity 6 LTS 버전 (`6000.7`, 2026년 12월 출시 최신 LTS)
- `unity.renderPipeline`: 렌더 파이프라인 (`URP`)
- `unity.graphicsAPI`: 우선 그래픽 API (`Direct3D11`)
- `unity.targetFPS` / `fallbackFPS`: 목표 60 FPS / 최소 안정 30 FPS
- `project.name` / `project.path`: Unity 프로젝트 이름 및 상대 경로
- `git.enabled` / `git.useLFS`: Git 및 Git LFS 사용 여부
- `performance.*`: MSAA(`2`), 최대 텍스처(`2048`), Shadow Distance(`40`), Baked Lighting 우선 여부
