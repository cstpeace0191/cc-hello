#!/usr/bin/env bash
# 1~2단계: 가상환경 → 편집 설치 · 테스트 → 빌드 → 검사 → wheel 설치 확인 (Linux · macOS · Git Bash)
set -euo pipefail
cd "$(dirname "$0")/.."

python -m venv .venv
source .venv/bin/activate 2>/dev/null || source .venv/Scripts/activate   # Git Bash(Windows)
python -m pip install --upgrade pip build twine pytest

pip install -e ".[dev]" && pytest        # 편집 모드로 설치 후 테스트
rm -rf dist && python -m build           # dist/ 에 wheel + sdist 생성
twine check dist/*                       # 메타데이터 검사
ls -l dist

# wheel 내부 구조 보기 (dist-info: METADATA · WHEEL · RECORD · entry_points.txt)
python -m zipfile -l dist/*.whl

# 깨끗한 환경에서 wheel 설치 확인
deactivate
python -m venv .venv-clean
source .venv-clean/bin/activate 2>/dev/null || source .venv-clean/Scripts/activate
pip install dist/*.whl
cc-hello Kim                              # → Hello, Kim! (from cc-hello)
