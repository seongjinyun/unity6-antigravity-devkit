---
name: token-optimization
description: 대규모 코드베이스 탐색, 긴 문서 분석, 서브 에이전트 위임, 반복 작업 및 컨텍스트 관리 시 토큰 사용량을 최소화해야 할 때 사용한다.
---
# 토큰 최적화 (`token-optimization`)

## 사용 기준
- 파일 3개 이상 탐색, 긴 로그/문서 분석, 서브 에이전트 호출 전, 대화가 길어졌을 때 적용한다.

## 작업 절차
1. **필요 범위만 읽기**: 검색으로 위치를 좁힌 뒤 필요한 줄 범위만 읽는다.
   - 탐색 제외: `node_modules/`, `build/`, `dist/`, `.dart_tool/`, `.gradle/`, `.git/`, `*.lock`, 대용량 에셋.
2. **요약 문서 재사용**: 전체 폴더 스캔 대신 `PROJECT_OVERVIEW.md`, `ARCHITECTURE.md`, `DEVELOPMENT_STATUS.md`, `TECH_STACK.md`, `CHANGELOG.md`를 우선 읽는다.
3. **서브 에이전트 위임 최소화**: 단순 작업은 메인이 직접 처리하고, 병렬 이득이 클 때만 `[목표 / 대상 경로 / 제약 / 출력 형식]`만 전달한다.
4. **불필요한 MCP/Skills 비활성화**: 현재 도메인(`game`/`web`/`app`) 프로파일에 맞는 항목만 활성화한다.
5. **긴 대화 정리**: 마일스톤 종료 시 `DEVELOPMENT_STATUS.md`를 갱신하고 `/compact` 또는 새 대화를 권장한다.

## 출력 형식
- 전체 코드 재출력·전체 로그 덤프 금지
- `[변경 파일 / 핵심 요약 / 검증 결과 / 다음 작업]` 4항목 이내로 간결 보고