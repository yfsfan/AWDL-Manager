# macOS용 AWDL Manager

**v0.3.3 개발 미리보기** — 실제 네트워크 경로에 따라 AWDL을 관리하여 Wi-Fi 지연 변동을 줄입니다.

[English](../README.md) · [다운로드](https://github.com/yfsfan/AWDL-Manager/releases) · [보안](../SECURITY.md) · [테스트](TESTING.md)

<p align="center">
  <img src="awdl-manager-v0.3.2.webp" alt="AWDL Manager v0.3.2 실제 화면: 유선 연결, AWDL 활성화, 서비스 실행 중" width="320">
</p>

<p align="center"><sub>AWDL Manager v0.3.2 실제 화면: 유선 연결, AWDL 활성화, 서비스 실행 중</sub></p>

v0.3.2는 Apple Silicon Mac 한 대에서 설치 및 아이콘 숨기기 초기 테스트를 완료했습니다. 나머지 검증은 [테스트 기록](TESTING.md)을 참조하세요.

## 기능
- Automatic: Wi-Fi에서는 AWDL을 억제하고 유선에서는 허용하며 전환 시 한 번 복원을 시도합니다. 알 수 없는 경로는 변경하지 않습니다. Block은 재활성화 시 차단, Allow는 지속적으로 강제하지 않고 허용합니다.
- VPN 기본 경로에서 단일 물리 IPv4 게이트웨이를 통해 실제 인터페이스를 확인합니다. 여러 게이트웨이 또는 불명확한 경로는 추측하지 않습니다.
- AW/DL 메뉴 아이콘(진한 UP, 흐린 DOWN, ? 미확인), 선택적 모드 표시, 네트워크·AWDL·서비스 3열 상태 패널.
- C 데몬은 부팅 시, Swift/AppKit 메뉴는 로그인 시 시작(별도 설정 가능). 경로 이벤트, 250ms 최소 간격, 5초 보조 검사.
- 현재 콘솔 관리자는 모드 변경 시 반복 암호 입력이 필요 없습니다. 동일 사용자 프로세스에도 이 제한 권한이 부여됩니다. GUI는 root로 실행되지 않습니다.
- Apple Silicon/Intel 범용 PKG 및 제거 패키지. 외부 런타임 의존성, 원격 측정, SUID, SIP 변경 없음.

**메뉴 막대 아이콘 숨기기**는 아이콘만 숨기며 서비스, 모드, 로그인 설정을 변경하지 않습니다. 관리자 인증은 필요하지 않습니다. 로그인 실행과 업데이트 시 설정을 유지하고, 숨긴 동안 메뉴 상태 갱신을 중단합니다. 응용 프로그램 또는 Spotlight에서 AWDL Manager를 다시 열면 아이콘이 표시됩니다. 서비스를 중지하려면 AWDL Manager를 종료하세요.

**Show Mode in Menu Bar** 및 **Start Menu at Login**은 네이티브 체크 메뉴 항목입니다. 체크는 활성화를 뜻하며 선택하여 전환합니다. 로그인 설정은 사용자 launchd 설정을 읽고 변경 후 재확인하며 시스템 서비스는 제어하지 않습니다. 상태를 확인할 수 없으면 조작할 수 없습니다. 추가 폴링 없이 설정을 유지합니다. 화면은 v0.3.2이며 v0.3.3 공개 전에는 CI에서 받으세요.

## 설치 및 업데이트
빌드 대상 macOS 13 이상. 실제 테스트는 Apple Silicon Mac 한 대에 한정됩니다. Developer ID 서명 및 공증 없음. 소스를 검토하고 Gatekeeper 또는 SIP를 비활성화하지 마세요.

[Releases](https://github.com/yfsfan/AWDL-Manager/releases) 또는 [CI](https://github.com/yfsfan/AWDL-Manager/actions)에서 PKG 및 SHA256SUMS.txt를 받아 `shasum -a 256 -c SHA256SUMS.txt`로 무결성을 확인합니다(신원 인증 아님). `AWDL-Manager-0.3.3-preview.pkg`를 실행하고 인증합니다. 신규 설치는 Automatic. 정상 v0.2/v0.3 자동 감지 PKG는 덮어쓰기 가능하며 현재 메뉴 종료 및 재시작을 시도하고 모드와 로그인 설정을 유지합니다. 다른 사용자의 메뉴를 종료하세요. CLI, 사용자 설정, 불완전하거나 비활성화된 설치는 대상이 아닙니다. 백업 후 진행하고 메뉴가 없으면 Applications에서 실행합니다.

## 사용, 빌드 및 제거
메뉴를 열고 Option(⌥) 키를 누르면 Open Project가 Copy Diagnostics로 바뀝니다.

Copy Diagnostics는 요청 시 상태만 복사하며 원시 로그, 사용자 이름, IP를 포함하지 않습니다. AWDL Manager를 종료하면 데몬을 중지하고 AWDL 복원을 시도합니다.
Xcode Command Line Tools 설치 후 일반 사용자로 `make test`, `make pkg` 실행(build/dist/). CLI, 사용자 지정 경로 및 복구는 [상세 설명](../README.md)을 참조하세요.
모든 메뉴를 종료한 후 `AWDL-Manager-Uninstall-0.3.3-preview.pkg`(Install 버튼은 제거 수행) 또는 검토한 소스의 `sudo /bin/bash uninstall.sh`를 실행합니다. 서비스 및 알려진 파일을 제거하고 AWDL 복원을 시도합니다. 사용자 설정의 완전 제거는 보장하지 않습니다.


종료 및 중지 후 다시 열 때 관리자 인증이 필요할 수 있습니다. 평소 모드 변경에는 반복 인증이 필요하지 않습니다. 모드와 자동 시작 설정은 유지됩니다. 실패 시 메뉴를 유지하고 Start Service로 재시도할 수 있습니다. 덮어쓰기 업데이트 전에 서비스를 시작하세요.

## 제한
AirDrop, Sidecar, P2P AirPlay에 영향을 줄 수 있으며 시스템의 활성화 시도나 지연 급증을 완전히 막지 못합니다. 알 수 없는 경로에서는 이전 비활성화를 복원하지 않습니다. 일반 업데이트, 재부팅, 유선 절전 복귀, 비관리자 거부, 제거 및 재설치를 초기 확인했습니다. 장애 복구, 다른 하드웨어/OS, 다중 사용자 및 장기 전력 테스트는 미완료입니다. 안정판이나 감사된 제품이 아닙니다.

MIT 라이선스. Apple과 무관합니다.
