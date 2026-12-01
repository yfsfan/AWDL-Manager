# macOS용 AWDL Manager

## v0.2.0 미리보기

자동 인터페이스 감지, 메뉴 막대, 8개 언어 및 macOS 13 이상용 유니버설 PKG 빌드를 추가했습니다. 데몬은 부팅 시, 메뉴는 로그인 시 시작하며 메뉴 시작 설정은 별도로 변경할 수 있습니다. 모드 변경에는 관리자 인증이 필요합니다. 서명 및 공증되지 않은 미리보기로 기존 버전을 먼저 제거해야 합니다. `make pkg`로 `build/dist/`에 생성합니다. [최신 설명](../README.md)을 참조하세요. 아래는 이전 CLI 설치 참고입니다.

**v0.1.0 실험적 소스 미리보기.** 실제 LAN 경로에 따라 AWDL을 관리하여 Wi-Fi 지연과 지터를 줄입니다.

[English](../README.md) · [보안](../SECURITY.md) · [테스트](TESTING.md)

## 기능
auto: Wi-Fi 경로에서 AWDL 억제, 지정된 유선 인터페이스에서 허용, 알 수 없는 경로에서는 변경하지 않음. block: 다시 활성화되면 비활성화. allow: 허용. status: 상태 표시. 라우팅 이벤트와 5초 보조 검사를 사용합니다. macOS의 활성화 시도 자체를 막지는 못하며 AirDrop 등의 기능이 제한될 수 있습니다.

## 설치
macOS, Xcode Command Line Tools, 관리자 권한이 필요합니다. 소스 검토 후 일반 사용자로 빌드하세요.
```sh
make test
make
networksetup -listallhardwareports
route -n get 192.168.1.1
```
아래는 예시입니다. 실제 LAN IPv4 및 인터페이스로 바꾸세요. 유선 인터페이스가 없으면 - 를 사용하세요.
```sh
sudo /bin/bash install.sh 192.168.1.1 en0 en5,en6
```
SUID나 SIP 변경, 추가 코드 다운로드는 없습니다. 권한 검사 실패 시 시스템 권한을 완화하지 마세요.

## 제어 및 제거
```sh
CTL=/Library/PrivilegedHelperTools/io.github.awdlmanager/awdlctl
"$CTL" status
sudo "$CTL" block
sudo "$CTL" allow
sudo "$CTL" auto
sudo /bin/bash uninstall.sh
```
업데이트 전에 제거한 후 다시 빌드하세요. 메뉴 막대 GUI가 없으며 실제 Mac, 잠자기 복귀, 전력 사용 및 유선 전환은 검증되지 않았습니다. 알 수 없는 경로에서 AWDL이 꺼진 상태라면 allow를 사용하세요. MIT 라이선스.
