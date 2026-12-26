---
name: deployment
description: CI/CD 설정(GitHub Actions, Codemagic), 릴리스 빌드, 스테이징/운영 배포, 버전 태깅 및 배포 전 체크리스트 점검 시 사용한다.
---
# 배포 및 릴리스 절차 (`deployment`)

## 사용 기준
- 공개 배포, 스토어/TestFlight 빌드, 릴리스 태그 생성, CI/CD 워크플로우 수정 시 적용한다.
- **공개 배포·운영 DB 마이그레이션·유료 서비스 활성화는 반드시 사용자 사전 승인을 받는다.**

## 배포 전 필수 체크리스트
1. **테스트·분석 통과**: `testing` 절차 통과 여부 확인
2. **보안 점검**: 시크릿/API 키/`.env`/키스토어 Git 미포함 확인 (`security-review`)
3. **환경변수 분리**: 운영/개발 환경 분리, 원격은 `Settings > Environment` 또는 CI Secrets 사용
4. **롤백 계획**: 장애 시 이전 버전으로 복구하는 방법과 DB 역마이그레이션 여부 확인
5. **변경 기록 갱신**: `CHANGELOG.md`와 `DEVELOPMENT_STATUS.md` 업데이트

## 출력 형식
- 배포 대상/버전 | 사전 점검 결과 | 승인 필요 항목 | 롤백 방법 | 배포 후 확인 항목