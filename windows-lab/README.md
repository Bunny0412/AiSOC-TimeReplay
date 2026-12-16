# AiSOC v24.4.0 Windows 검증 환경

공식 v24.4.0 태그 기반으로 가이드 ver.2의 Time Replay Cases를 검증한다. 이 구성은 v22와 같은 고정 컨테이너명과 포트를 사용한다. v22를 먼저 종료한 환경에서 실행한다.

1. 순정 기준선은 PowerShell에서 `./windows-lab/Start.ps1 -Stock`으로 기동한다.
2. 그래프 연결과 실습 탐지 규칙을 적용하려면 `./windows-lab/Start.ps1`을 실행한다. 이 명령은 v24 수집기를 빌드하고 그래프와 Inbox 테스트를 실행한다.
3. Time Replay의 API 주소를 `http://127.0.0.1:3000/api/v1`, 수집 주소를 `http://127.0.0.1:8081`로 설정한다. Cases에서 가이드의 로그 묶음을 열고 AiSOC 전송 모드로 재생한다.

Time Replay Windows 소스는 [v22 검증에 사용한 커밋](https://github.com/Bunny0412/AiSOC-TimeReplay/commit/9cd62d4b3550b0ce062956803a142402b8a9e1da)의 소스 사본이다. 실습 로그와 실행 환경에서 생성된 자격증명은 이 브랜치의 추가 변경에 포함되지 않는다.
