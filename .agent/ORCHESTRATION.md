# Antigravity Unity 6 오케스트레이션 및 토큰 최적화 규칙

> 이 문서는 **Google Antigravity** 전용 프로젝트 단위 설정입니다. 기존 전역/Google Cloud 공통 환경은 변경하지 않습니다. (Claude Code 미사용)

## 1. 작업별 역할 분담

| 작업 영역 | 담당 Skill | 핵심 책임 |
|---|---|---|
| 전체 작업 관리 | Orchestrator (메인 Agent) | 단계 분배, 승인 게이트, 결과 통합 |
| 게임 그래픽 방향 | `game-art-director` | 스타일·팔레트·조명 일관성, 시각 품질 기준 |
| 에셋 조사 및 검색 | `asset-researcher` | 실제 에셋 검색, 비교, 라이선스 검증 |
| Unity 에셋 적용 | `unity-asset-integrator` | Import, URP 머티리얼, Prefab/Collider/Animator, Scene 배치 |
| 맵 및 공간 구성 | `level-designer` | 레이아웃, 동선, 카메라, 조명, 환경 장식 |
| 화면 품질 검증 | `visual-qa` | 실제 Scene/Game View 기준 독립 검수 |

### 공통 개발 Skills (`ai-dev-core` 동기화 8종)

| Skill | 활용 영역 |
|---|---|
| `core-workflow` | 개발 시작·진행·종료 워크플로우, 컨텍스트 복구, 모델/서브 에이전트 판단 |
| `token-optimization` | 대규모 탐색·문서 분석·컨텍스트 관리 시 토큰 최적화 |
| `architecture-design` | 프로젝트 구조, 모듈 분리, 상태/데이터/API 아키텍처 설계 |
| `api-document-analysis` | 외부 API/SDK 문서, Unity 패키지 변경 로그 및 기술 스펙 분석 |
| `code-review` | C# 스크립트/PR/커밋 diff 리뷰, 버그·성능·회귀 위험 점검 |
| `testing` | EditMode/PlayMode 단위·통합 테스트 설계, 정적 분석 및 회귀 검증 |
| `security-review` | 외부 패키지/플러그인/스크립트 보안 점검 및 민감 정보 유출 방지 |
| `deployment` | Windows/Steam 빌드, CI/CD, 릴리스 체크리스트 및 버전 태깅 |

## 2. 작업 진행 원칙
- 문서 조사와 코드 작성은 분리한다.
- 에셋 조사(`asset-researcher`)와 실제 적용(`unity-asset-integrator`)은 분리한다.
- 구현 후 반드시 별도의 검증(`visual-qa`) 과정을 거친다.
- 단순한 작업에 불필요한 서브 Agent를 호출하지 않는다.

## 3. 토큰 최적화 규칙
- 전체 프로젝트 파일을 매번 읽지 않고 작업에 필요한 파일만 읽는다.
- 기존 조사 결과를 `docs/ASSET_INVENTORY.md`, `docs/ASSET_LICENSES.md`에 저장하고 재활용한다.
- 동일한 에셋 검색을 중복 수행하지 않는다.
- Agent 간 전체 대화 대신 **요약 결과와 변경 파일 목록**만 전달한다.
- 긴 작업은 Phase 단위로 나누어 진행한다.
