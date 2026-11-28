# 1~2단계: 가상환경 → 편집 설치 · 테스트 → 빌드 → 검사 → wheel 설치 확인 (Windows PowerShell)
# 실행: powershell -ExecutionPolicy Bypass -File scripts\01_local_build.ps1
$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")

python -m venv .venv
.\.venv\Scripts\python -m pip install --upgrade pip build twine pytest

.\.venv\Scripts\pip install -e ".[dev]"
.\.venv\Scripts\pytest
if (Test-Path dist) { Remove-Item -Recurse -Force dist }
.\.venv\Scripts\python -m build
.\.venv\Scripts\twine check (Get-ChildItem dist\*).FullName
Get-ChildItem dist

# wheel 내부 구조 보기
$whl = (Get-ChildItem dist\*.whl).FullName
.\.venv\Scripts\python -m zipfile -l $whl

# 깨끗한 환경에서 wheel 설치 확인
python -m venv .venv-clean
.\.venv-clean\Scripts\pip install $whl
.\.venv-clean\Scripts\cc-hello Kim        # → Hello, Kim! (from cc-hello)
