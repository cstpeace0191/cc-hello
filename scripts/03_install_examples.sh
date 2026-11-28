#!/usr/bin/env bash
# 4단계: 설치 방법 ①~③ (OWNER 를 바꿔서 한 줄씩 실행)
OWNER=my-org
VER=0.1.0

# ① GitHub Release 첨부 파일로 설치
pip install "https://github.com/$OWNER/cc-hello/releases/download/v$VER/cc_hello-$VER-py3-none-any.whl"
#    requirements.txt:  cc-hello @ https://github.com/<OWNER>/cc-hello/releases/download/v0.1.0/cc_hello-0.1.0-py3-none-any.whl

# ② Git 저장소에서 직접 설치 (빌드 없이)
pip install "git+https://github.com/$OWNER/cc-hello.git@v$VER"
#    비공개 저장소: git+ssh://git@github.com/<OWNER>/cc-hello.git@v0.1.0

# ③ ghcr.io(GitHub Packages)에서 ORAS로 내려받은 뒤 설치 (두 단계)
#    비공개 패키지면 먼저 로그인 (read:packages 권한 토큰):
#    echo "$GITHUB_TOKEN" | oras login ghcr.io -u <user> --password-stdin
oras pull "ghcr.io/$OWNER/cc-hello/cc-hello:v$VER" -o ./pkgs
pip install "./pkgs/cc_hello-$VER-py3-none-any.whl"

# 저장 구조 확인: manifest(JSON) · 태그 목록
oras manifest fetch "ghcr.io/$OWNER/cc-hello/cc-hello:v$VER" | python -m json.tool
oras repo tags "ghcr.io/$OWNER/cc-hello/cc-hello"

cc-hello Kim
