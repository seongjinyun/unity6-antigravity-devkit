# Unity 6 Antigravity DevKit (`unity6-antigravity-devkit`)

Google Antigravity 기반 **Unity 6.7 LTS** 3D Low Poly 게임 개발환경 및 에셋 관리·자동화 시스템입니다.

## 주요 구성

- **Unity 프로젝트 기본 구조**: `UnityGame/Assets/_Project/...`, `ThirdParty/`, `Plugins/`, `Packages/`, `ProjectSettings/`
- **Antigravity Unity 전용 Skills (5종)**: `.agent/skills/`
  - `game-art-director`
  - `asset-researcher`
  - `unity-asset-integrator`
  - `level-designer`
  - `visual-qa`
- **오케스트레이션 & 토큰 최적화 규칙**: `.agent/ORCHESTRATION.md`
- **에셋·아트·QA 관리 문서**: `docs/`
  - `ART_DIRECTION.md`
  - `ASSET_INVENTORY.md`
  - `ASSET_LICENSES.md`
  - `VISUAL_QA.md`
- **Windows 개발환경 자동화 스크립트**: `tools/setup/`
  - `Check-Environment.ps1`
  - `Setup-Environment.ps1`
  - `Setup-UnityProject.ps1`
  - `Setup-Git.ps1`
  - `Setup-ProjectFolders.ps1`
  - `Verify-Environment.ps1`
  - `config.json`
  - `README.md`

## 대상 사양 및 기술 스택
- OS: Windows 10/11 (PowerShell 자동화 스크립트 기준)
- PC 기준: Intel Core i5-11300H / RAM 16GB / NVIDIA RTX 3050 Laptop GPU
- 엔진: Unity 6.7 LTS (`6000.7`) / URP Forward Renderer / DirectX 11 우선
- 스타일/카메라: 3D Low Poly / 3인칭·자유 카메라 / 목표 60 FPS (최소 30 FPS 안정)

## Windows에서 빠른 시작

```powershell
.\tools\setup\Check-Environment.ps1
.\tools\setup\Setup-Environment.ps1 -DryRun
.\tools\setup\Setup-Environment.ps1
```
