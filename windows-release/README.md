# AiSOC v22.2.0 Windows 배포

원본 파일은 AiSOC `v22.2.0` 커밋 `6d0a49702d03e01382f0be962fb37fc91399cfcf`에서 가져왔다. 배포는 원본과 파일 트리가 동일한 이 저장소의 기준 커밋 `87375632a7085ec5233d778b806bfe04bc8d3099`을 기준으로 한다.
원본 소스 폴더는 유지하고, 변경은 `windows-release/patches`에 Git diff로 보관한다.

| 패치 | 내용 |
|---|---|
| 01 | Explore의 생성 쿼리 재실행 및 화면 테스트 |
| 02 | 자연어 검색 조건, 이벤트 저장소 쿼리 및 API 테스트 |
| 03 | Hunt 화면, 검색 API 연결 및 테스트 |
| 04 | Copilot의 경보 기록 조회 |
| 05 | 기존 개발 환경의 탐지·수집 Compose 오버레이 |
| 06 | Agents의 Hunt 조회 및 백엔드 연결 |
| 07 | 재생 로그의 Syslog·LEEF 증적 매핑 |
| 08 | 재생된 Wazuh의 cron·PHP 정리 감사 기록 자동 경보 제외 |
| 09 | 자동 포렌식 모델 응답을 JSON 객체 형식으로 요청 |

## 배포 전 개발 환경에서 AiSOC 실행

Windows에서는 Docker Desktop을 실행하고 개발에 사용할 WSL 배포판의 Docker 연동을 켠다.
이후 WSL 터미널에서 Git, GNU Make, Docker Compose가 실행되는지 확인한다.
이미 AiSOC가 실행 중인 PC에서는 개발 환경을 올리기 전에 기존 서비스와 포트가 겹치는지 확인한다.

```bash
git --version
make --version
docker info --format '{{.OSType}}'
docker compose version
```

저장소의 `Makefile`이 보이는 루트 폴더에서 **Full 구성**을 시작한다. 실습의 Explore 이벤트 레이크와 그래프 기능에는 Full 구성을 사용한다.

```bash
make up-full
make status
make doctor PROFILE=full
```

`make up-full`은 `.env`를 준비하고, Docker Compose의 Full 프로필로 서비스를 올린 뒤 관리자 계정을 준비한다.
콘솔에 출력된 주소를 열고 최초에 표시된 관리자 이메일과 비밀번호로 로그인한다.
이미 관리자 계정이 있으면 기존 로그인 정보를 사용한다. 계정 생성에 실패했다면 진단 후 `make bootstrap`으로 다시 시도한다.
`make up`은 기본 Core 구성을 시작한다.

개발 환경에서 변경 전 동작을 확인한 뒤 수정할 부분에 따라 작업한다.

- AiSOC 앱 변경은 `windows-release/patches/`에 기준 소스에 적용할 Git 패치로 정리한다.
- Time Replay 변경은 `windows-release/TimeReplay/`의 소스를 수정한다.
- 배포판의 실행 스크립트와 설정은 `windows-release/package/`에서 수정한다.

개발 환경에서 수정 기능을 검증하려면 해당 패치를 적용한 소스와 그 소스로 빌드한 이미지를 사용한다.
`make up-full`만 실행하면 Compose에 지정된 이미지가 올라간다. 테스트를 마친 개발 스택은 `make down`으로 종료할 수 있다.

## Deploy-Windows.ps1 사용법

개발 환경에서 확인한 변경을 패치와 배포 파일에 반영한 뒤 Windows PowerShell에서 아래 절차를 진행한다.
배포 스크립트는 저장소의 기준 커밋으로 별도 작업 디렉터리를 만들고 패치를 적용한다.
그 소스로 배포 대상 Docker 이미지와 Time Replay 실행 파일을 빌드한 뒤, 번들 이미지·실행 스크립트·시나리오를 모아 TAR를 만든다.

### 1. 빌드 환경 준비

Windows PowerShell, Git, Python 3.12 이상, Docker Desktop이 필요하다. Docker Desktop을 실행한 뒤
`docker info --format '{{.OSType}}'`의 결과가 `linux`인지 확인한다.
Web 이미지를 빌드할 때 패키지 레지스트리 접근이 필요할 수 있다.

파일 탐색기에서 `windows-release` 폴더가 보이는 저장소 루트를 연다. 주소 표시줄에
`powershell`을 입력하고 Enter를 누르면 해당 폴더에서 PowerShell이 열린다.
이 위치에서 아래 명령을 실행한다.

### 2. 패치 적용 확인

아래 명령은 AiSOC v22.2.0 기준 소스에 배포 패치가 적용되는지 확인한다.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\windows-release\Deploy-Windows.ps1 -CheckOnly
```

### 3. Windows 배포 TAR 생성

아래 예시는 저장소 루트의 `release-output` 폴더에 배포 결과를 만든다. 같은 이름의 TAR가 이미 있는 경우 새 출력 폴더를 지정한다.

```powershell
$output = '.\release-output'
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\windows-release\Deploy-Windows.ps1 -OutputDirectory $output
```

완료되면 출력 폴더에 `AiSOC-Windows-v22.2.0.tar`와 검증용 `AiSOC-Windows-v22.2.0.tar.sha256`이 생성된다.
`-OutputDirectory`를 생략하면 저장소 폴더와 같은 위치에 `aisoc-release-output` 폴더를 사용한다.

### 로컬 입력 TAR 사용

기본 실행은 `inputs.json`에 지정된 GitHub Release에서 입력 파일을 가져온다.
각 조각과 합친 TAR의 SHA-256을 확인하고, 출력 폴더의 `inputs/`에 보관한다.
아래 예시는 저장소 루트의 `inputs` 폴더에 입력 TAR와 대응하는 `.tar.sha256` 파일을 함께 둔 경우다.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\windows-release\Deploy-Windows.ps1 -OutputDirectory '.\release-output' -BasePackage '.\inputs\AiSOC-Windows-v22.2.0.tar'
```

입력 TAR는 Ollama, 모델, 시나리오, WebView2 설치 파일과 재빌드 대상 이외의 이미지·탐지 콘텐츠를 제공한다.

## 코드 수정 위치

- AiSOC 변경은 `windows-release/patches/`에 원본 기준 Git 패치로 추가한다.
- Time Replay는 `windows-release/TimeReplay/`에서 직접 수정한다. 배포 때 현재 소스로 Windows x64 실행 파일을 새로 빌드한다.
- 시작·재시작·초기화·GPU 설정 PowerShell과 Windows Compose 오버레이는 `windows-release/package/`에서 수정한다.
  이 폴더 구조가 최종 TAR에 반영된다.
- 05번 패치는 개발용 바인드 마운트 설정이다. 배포에서는 `package/`의 이미지 기반 Compose 오버레이를 사용한다.

배포 스크립트는 작업 폴더에서 패치를 적용하고 API·Agents·Ingest·Fusion·Web 이미지를 빌드한다.
Time Replay는 버전이 고정된 Go 컨테이너에서 빌드하고, Windows 테스트와 시나리오 파싱을 실행한다.
이후 Compose 태그, 이미지 목록과 SHA-256을 갱신하고, 최초 및 반복 설치 구성 검증을 거쳐 최종 TAR를 생성한다.
실행 로그와 실패 시 진단에 사용할 작업 폴더는 출력 폴더의 `aisoc-stage-*`에 남는다.
출력 디렉터리에는 기존 최종 TAR와 겹치지 않는 경로를 사용한다.

`-CheckOnly`는 패치 적용 가능 여부를 검사한다. 배포 스크립트의 구성 검증은 전체 서비스 기동과
실제 입력·검색·GPU 추론을 통한 종단 간 검증을 대체하지 않는다.
