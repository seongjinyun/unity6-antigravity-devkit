# ART DIRECTION (Unity 6 · 3D Low Poly)

> 상태: 기반 구축 단계 (게임 장르 및 콘셉트 미확정)

## 1. 기본 시각 방향
- **그래픽 스타일**: 3D Low Poly (스타일 통일성 최우선)
- **카메라**: 3인칭(Third Person) / 자유 카메라(Free Camera)
- **렌더 파이프라인**: Unity 6.7 LTS + URP Forward Renderer (DirectX 11 우선)
- **목표 플랫폼**: Windows PC / Steam

## 2. 성능 및 렌더링 기준
대상 PC 사양: Intel Core i5-11300H / RAM 16GB / NVIDIA RTX 3050 Laptop GPU
- MSAA: `2x`
- 텍스처 해상도: `1K ~ 2K` 중심 (불필요한 4K 텍스처 지양)
- Shadow Distance: `30 ~ 50m` (기본값 `40m`)
- 조명: Baked Lighting 우선, 무거운 실시간 GI 및 후처리 최소화
- 프레임 목표: `60 FPS` (안정성 확보가 필요한 경우 `30 FPS`)

## 3. 색상 팔레트 & 분위기 (콘셉트 확정 후 기입)
- 주조색(Primary): _미정_
- 보조색(Secondary): _미정_
- 강조색(Accent): _미정_
- 조명 무드: _미정_

## 4. 품질 금지 원칙
- 기본 도형(Cube, Sphere, Capsule 등)을 최종 디자인으로 남기지 않는다.
- 임시 Material을 최종 그래픽으로 사용하지 않는다.
- 서로 다른 아트 스타일의 에셋을 무분별하게 혼합하지 않는다.
