#!/usr/bin/env bash
# 3단계: GitHub에 올리고 v0.1.0 태그 push → release.yml 이 Release 첨부 + ghcr.io 저장
# 먼저: GitHub에 빈 저장소 my-org/cc-hello 를 만들고 아래 OWNER 를 본인 계정/조직으로 바꾼다.
set -euo pipefail
OWNER=my-org
cd "$(dirname "$0")/.."

git init -b main 2>/dev/null || true
git add .
git commit -m "release: v0.1.0"
git remote add origin "https://github.com/$OWNER/cc-hello.git" 2>/dev/null || true
git tag v0.1.0                    # pyproject.toml 의 version 과 같아야 함 (워크플로가 검사)
git push origin main --tags

# 다음 버전: pyproject.toml version 을 0.2.0 으로 → commit → git tag v0.2.0 → git push origin main --tags
