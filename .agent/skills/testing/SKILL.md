---
name: testing
description: 단위·위젯·통합·E2E 테스트 설계 및 실행, 정적 분석/린트 검증, 회귀 테스트 확인 시 사용한다.
---
# 테스트 및 검증 (`testing`)

## 사용 기준
- 기능 구현, 버그 수정, 리팩터링, PR 푸시 전 항상 적용한다.

## 작업 절차
1. **스택별 검증 명령 실행**:
   - Flutter: `flutter analyze`, `flutter test`
   - Node/Web: `npm run lint`, `tsc --noEmit`, `npm test` (웹 UI는 Playwright/브라우저 확인)
   - Python: `pytest`, 린터(`ruff` 등)
   - Java/Spring: `./gradlew test` 또는 `./mvnw test`
   - Godot: `gdtoolkit`, `GdUnit4`/`GUT`
2. **원격 vs 로컬 구분**: 원격 Linux VM에서 실행 불가능한 항목(iOS Xcode, 실기기 위젯, USB 디버깅)은 명확히 "미실행(로컬/CI 확인 필요)"으로 분리 기록한다.
3. **실패 대응**: 전체 로그 대신 핵심 오류 원인·스택·재현 조건만 추출한다.

## 출력 형식
- 실행 항목 표: `검증 항목 | 명령 | 결과(통과/실패/미실행) | 비고`
- 실패 시 원인 요약 및 다음 조치 1~3줄