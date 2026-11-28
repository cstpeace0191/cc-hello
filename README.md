# cc-hello — pip 패키지 만들기 · GitHub 저장 실습

Cloud Computing 9주차(GitHub Actions · CI/CD · GitOps) 실습용 예제 패키지입니다.
**패키지 만들기 → 로컬 빌드 → GitHub Actions로 자동 저장 → 설치**를 한 번에 따라 할 수 있습니다.

> **먼저 알아둘 점:** GitHub Packages는 Python(PyPI) 레지스트리를 지원하지 않습니다
> (지원 형식: Container(ghcr.io) · npm · Maven/Gradle · NuGet · RubyGems).
> 그래서 이 실습은 GitHub 안에서 아래 방법으로 pip 패키지를 저장하고 배포합니다.

| 방법 | 저장 위치 | `pip install` | 이 저장소에서 |
|---|---|---|---|
| ① GitHub Releases | Release 첨부 파일(.whl · .tar.gz) | ✅ URL로 설치 | `release.yml` 자동 |
| ② Git 직접 설치 | Git 저장소 | ✅ `git+https://…` | 설정 불필요 |
| ③ ghcr.io (OCI 아티팩트) | GitHub Packages | ❌ ORAS로 받은 뒤 설치 | `release.yml` 자동 |
| ④ 정식 Python 레지스트리 | TestPyPI · PyPI / GCP Artifact Registry | ✅ 이름으로 설치 | 선택 (`PUBLISH_PYPI`, `04_artifact_registry.sh`) |

## 파일 구성

```
cc-hello/
├── pyproject.toml              # PEP 621 메타데이터 + hatchling 빌드 설정 (버전은 여기 한 곳)
├── README.md · LICENSE · .gitignore
├── src/cc_hello/               # src 레이아웃: 배포 이름 cc-hello, import 이름 cc_hello
│   ├── __init__.py             # greet, __version__ (설치된 메타데이터에서 읽음)
│   ├── core.py                 # greet()
│   └── cli.py                  # CLI 명령 cc-hello (project.scripts)
├── tests/test_core.py          # pytest
├── .github/workflows/
│   ├── ci.yml                  # push · PR → 테스트 (Python 3.10 · 3.12)
│   └── release.yml             # v* 태그 → 테스트 → 빌드 → ① Release · ③ ghcr.io · ④(선택) TestPyPI
├── Dockerfile                  # (참고) wheel을 이미지에 설치해 ghcr.io 컨테이너로 배포
└── scripts/
    ├── 01_local_build.ps1      # 로컬 빌드 · 테스트 · 설치 확인 (Windows)
    ├── 01_local_build.sh       # 같은 내용 (Linux · macOS · Git Bash)
    ├── 02_release.sh           # GitHub push + 태그 → 자동 배포 시작
    ├── 03_install_examples.sh  # 설치 방법 ①②③ + ghcr.io 저장 구조 확인
    └── 04_artifact_registry.sh # ④ GCP Artifact Registry 업로드 · 설치
```

## 1. 로컬에서 빌드하고 확인하기

Windows PowerShell:
```powershell
powershell -ExecutionPolicy Bypass -File scripts\01_local_build.ps1
```
Linux · macOS · Git Bash:
```bash
bash scripts/01_local_build.sh
```

스크립트가 하는 일:
```bash
python -m venv .venv && source .venv/bin/activate     # Windows: .venv\Scripts\activate
pip install --upgrade build twine pytest
pip install -e ".[dev]" && pytest                     # 편집 모드로 설치 후 테스트
python -m build                                       # dist/ 에 두 파일 생성
twine check dist/*                                    # 메타데이터 검사
pip install dist/cc_hello-0.1.0-py3-none-any.whl      # (새 가상환경에서) 설치
cc-hello Kim                                          # → Hello, Kim! (from cc-hello)
```
빌드 결과:
```
dist/
├── cc_hello-0.1.0-py3-none-any.whl    # wheel: 바로 설치되는 빌드 결과물 (zip 파일)
└── cc_hello-0.1.0.tar.gz              # sdist: 소스 배포판
```
wheel 내부 보기: `python -m zipfile -l dist/cc_hello-0.1.0-py3-none-any.whl`
(`cc_hello/` 코드 + `cc_hello-0.1.0.dist-info/` 의 METADATA · WHEEL · RECORD · entry_points.txt)

## 2. GitHub에 저장하기 (Actions 자동 배포)

1. GitHub에 빈 저장소 `<OWNER>/cc-hello`를 만듭니다.
2. `pyproject.toml`의 `Homepage`와 `scripts/*.sh`의 `OWNER=my-org`를 본인 계정/조직으로 바꿉니다.
3. 태그를 push합니다.
   ```bash
   git init -b main
   git add . && git commit -m "release: v0.1.0"
   git remote add origin https://github.com/<OWNER>/cc-hello.git
   git tag v0.1.0
   git push origin main --tags
   ```
4. **Actions** 탭에서 `release` 워크플로를 확인합니다. 끝나면 다음이 생깁니다.
   - **Releases → v0.1.0** 에 `.whl` · `.tar.gz` 첨부 (①)
   - **Packages → cc-hello/cc-hello** 에 OCI 아티팩트 (③) — 처음에는 비공개이며, 패키지 설정에서 Visibility를 바꿀 수 있습니다.

참고:
- 태그(`v0.1.0`)와 `pyproject.toml`의 `version`이 다르면 워크플로가 실패하도록 검사합니다.
- `GITHUB_TOKEN`만 사용하므로 따로 등록할 비밀 값이 없습니다.
- 운영 환경에서는 서드파티 액션(`oras-project/setup-oras` 등)을 커밋 SHA로 고정하는 것이 안전합니다.
- 다음 버전: `version = "0.2.0"` → commit → `git tag v0.2.0` → `git push origin main --tags`

## 3. 설치하는 방법

```bash
# ① Release 첨부 파일
pip install https://github.com/<OWNER>/cc-hello/releases/download/v0.1.0/cc_hello-0.1.0-py3-none-any.whl

# ② Git에서 직접 (빌드 없이)
pip install "git+https://github.com/<OWNER>/cc-hello.git@v0.1.0"

# ③ ghcr.io에서 내려받아 설치 (두 단계, oras CLI 필요)
oras pull ghcr.io/<OWNER>/cc-hello/cc-hello:v0.1.0 -o ./pkgs
pip install ./pkgs/cc_hello-0.1.0-py3-none-any.whl
oras manifest fetch ghcr.io/<OWNER>/cc-hello/cc-hello:v0.1.0    # 저장 구조(manifest) 확인
```
`requirements.txt` 예: `cc-hello @ https://github.com/<OWNER>/cc-hello/releases/download/v0.1.0/cc_hello-0.1.0-py3-none-any.whl`

**(참고) 컨테이너 이미지로 배포** — GitHub Packages가 정식 지원하는 방식이며, GitOps 흐름(App 저장소 → 이미지 → Config 저장소)과 같습니다.
```bash
python -m build
docker build -t ghcr.io/<OWNER>/cc-hello:0.1.0 .
docker run --rm ghcr.io/<OWNER>/cc-hello:0.1.0 Kim
```

## 4. (선택) 이름만으로 설치: 정식 Python 레지스트리

### TestPyPI / PyPI — Trusted Publishing (OIDC, 토큰 불필요)
1. [TestPyPI](https://test.pypi.org) → Account → Publishing → **Add a new pending publisher**
   - Owner/Repository: `<OWNER>/cc-hello`, Workflow: `release.yml`, Environment: `pypi`
2. GitHub 저장소 Settings → Environments 에 `pypi` 생성, Settings → Variables 에 `PUBLISH_PYPI = true`
3. 새 태그를 push하면 `publish-pypi` job이 OIDC 토큰(`id-token: write`)으로 업로드합니다.
4. 설치: `pip install -i https://test.pypi.org/simple/ cc-hello`

> 패키지 이름은 인덱스 전체에서 유일해야 합니다. `cc-hello`가 이미 있으면 `cc-hello-<학번>`처럼 바꾸세요.
> 실제 PyPI로 올리려면 `release.yml`에서 `repository-url` 줄을 지웁니다.

### GCP Artifact Registry (사내 비공개)
```bash
bash scripts/04_artifact_registry.sh      # 저장소 생성 → twine upload → pip install --index-url …/simple/
```
Actions에서는 `google-github-actions/auth`(Workload Identity Federation)로 인증하면 키 파일 없이 업로드할 수 있습니다.

## 정리

1. **만들기:** `pyproject.toml`(PEP 621) + src 레이아웃 → `python -m build` → wheel · sdist
2. **GitHub에 저장:** Release 첨부(설치가 쉬움) · ghcr.io OCI 아티팩트(보관용, 설치는 두 단계) · 컨테이너 이미지
3. **이름으로 설치:** PyPI(Trusted Publishing) · GCP Artifact Registry 같은 정식 Python 레지스트리
