# ANTI Shaders

Iris용 Minecraft Java 셰이더 팩. 독립 제작이며 BSL 코드/자산을 포함하지 않습니다.

- [다운로드 사이트](https://koyo141013.github.io/ANTI-Shaders/)
- [릴리스](https://github.com/koyo141013/ANTI-Shaders/releases)
- [업데이트 내역](CHANGELOG.md)

## v0.5.0 Afterglow

입체 구름 디테일 / 커스텀 낮·노을·밤 하늘 / 별·은하수·달 위상 / 젖은 표면 반사 / 물가 거품·물속 빛무늬 / 구름 이동과 자체 음영 / 하늘·구름·지형 물 반사 / 깊이별 물 흡수와 굴절 / 부드러운 실시간 그림자 / 빛기둥 / 날씨 대기 / 풀·나뭇잎 바람 / 주변광 차폐 / HDR·필믹 톤매핑.

## 설치

Releases 또는 사이트에서 ZIP을 내려받아, **현재 실행하는 Iris 프로필**의 `shaderpacks` 폴더에 압축 해제 없이 넣습니다. Iris에서 새 ZIP을 선택하고 셰이더를 켠 뒤 적용합니다.

셰이더 팩 설정에서 Performance / Balanced / Ultra 프로필을 선택할 수 있습니다. 기본은 Balanced입니다.

## 품질 목표와 검증

RTX 30 시리즈를 목표로 합니다. 하드웨어 RTX 레이트레이싱은 사용하지 않습니다.

| 시작 설정 | 그림자 | 구름 샘플 | SSR 샘플 |
|---|---|---|---|
| Performance | 2048 / 64블록 | 12 | 24 |
| Balanced | 2048 / 96블록 | 20 | 40 |
| Ultra | 4096 / 128블록 | 32 | 64 |

GPU별 실제 게임 FPS는 아직 측정하지 않았습니다. RTX 3060/노트북은 Performance, 3060 Ti~3070은 Balanced, 3080~3090은 Ultra를 시작점으로 시도할 수 있으며 성능을 보장하지 않습니다.

- v0.3.2: 사용자가 게임 실행 성공을 확인했습니다.
- v0.5.0: RTX 3060 Ti의 별도 OpenGL 컨텍스트에서 컴파일/링크 및 합성 렌더링 검사. 로컬 Iris 전처리 및 설정 파서 검사. 자세한 결과는 [검증 기록](validation/REPORT.md).
- 제작 대상: 사용자 지정 Minecraft 26.3 + Iris. 해당 버전의 전체 게임 로딩·플레이·FPS는 미검증입니다.
- SSR은 화면 밖 지형을 반사할 수 없습니다. 하늘과 간략 구름 반사로 대체합니다.
- 커스텀 하늘·구름·태양 대기와 젖은 반사는 오버월드용입니다. DH·사용자 차원·확장 렌더링 모드는 미검증입니다.
- 사이트의 구름 이미지는 실제 구름 코드를 별도 GPU 컨텍스트에서 렌더링한 기술 데모이며 게임 스크린샷이 아닙니다.

## 저장소 구조

`shaders/`는 팩 소스, `docs/`는 GitHub Pages 사이트, `validation/`은 검증 결과입니다. `docs/downloads/`의 ZIP은 로그인 없이 사이트에서 받을 수 있습니다.

## 다음 버전 게시

1. `shaders/`를 수정하고 Iris 실제 게임에서 테스트합니다.
2. `VERSION`, `CHANGELOG.md`, `docs/index.html`의 버전과 업데이트 내역을 수정합니다.
3. PowerShell에서 `./scripts/package.ps1`을 실행해 ZIP과 SHA256 목록을 생성합니다.
4. 변경사항을 main에 push하면 GitHub Pages가 갱신됩니다.
5. `v버전` 태그를 push하면 릴리스 워크플로가 ZIP을 GitHub Releases에 게시합니다. 릴리스 내용은 해당 버전의 CHANGELOG 항목을 사용합니다.

토큰이나 개인 경로를 저장소에 넣지 마세요. 오류 제보에는 마크/Iris/GPU 버전과 관련 오류 부분을 포함하세요.
