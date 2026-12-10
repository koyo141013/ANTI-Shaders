# ANTI v0.4.0 검증 기록

검사일: 2026-12-10 (Asia/Seoul)

## GPU 검사

NVIDIA GeForce RTX 3060 Ti / NVIDIA 560.94 / OpenGL 4.6의 숨겨진 별도 창으로 검사했습니다. Minecraft나 Iris의 전체 렌더링 파이프라인을 실행한 검사가 아닙니다.

- Performance, Balanced, Ultra 각각 66개 프로그램 쌍 / 132개 단계의 원본 GLSL 컴파일 및 링크 통과.
- 검사 시 버퍼 포맷 매크로를 외부 주입하지 않았습니다. include만 펼치고 선택한 프로필 값만 적용했습니다.
- 그림자 깊이 가림에 따른 픽셀 밝기 감소 확인.
- 물이 아닌 픽셀의 원본 색 유지, 물 마스크 및 하늘 반사 확인.
- SSR에서 테스트 지형 색이 하늘 대신 반사되는 것을 확인.
- 입체 구름의 시간 0초 / 90초 출력 차이 및 NaN/Inf 없는 출력 확인.
- 네더에서 태양/대기/구름 패스가 원본을 유지하는 중립 출력을 내는지 확인.

## Iris 파서 검사

설치된 로컬 Iris 1.11.1의 JcppProcessor, CommentDirectiveParser, ConstDirectiveParser, DispatchingDirectiveHolder를 사용했습니다. Minecraft 부팅을 피하기 위해 로깅 연결부만 테스트용으로 대체했습니다.

- 66개 fragment 프로그램의 전처리, 출력 버퍼 범위, vec4 설정 상수 처리 통과.
- 이전 `vec4(0.0)` 파싱 오류를 피하도록 초기 색은 네 성분을 명시했습니다.
- `RGBA16F` 이름을 GLSL 상수로 선언해 원본 컴파일이 가능하도록 했습니다.

## 사이트 및 배포

JavaScript 문법, 로컬 파일 링크, 다운로드 ZIP의 루트 및 include 경로, SHA256을 검사합니다. GitHub Pages와 Releases는 게시 후 별도로 확인합니다.

## 아직 확인하지 않은 사항

- v0.4.0의 Minecraft 26.3 전체 게임 로딩/플레이, 시각적 품질, FPS.
- RTX 3060/3070/3080/3090 및 노트북 GPU별 실게임 성능.
- 확장 렌더링 모드, Distant Horizons, 사용자 차원, AMD/Intel GPU.
- 자동화 검사 통과가 게임 내 호환성을 보장하지는 않습니다.

v0.3.2는 사용자가 실제 게임 실행 성공을 확인했습니다. 새 버전에서 문제가 있으면 사이트에서 이전 버전을 내려받을 수 있습니다.
