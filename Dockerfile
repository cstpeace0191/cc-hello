# 참고: wheel을 이미지에 설치해 ghcr.io(Container)로 배포 — GitHub Packages 정식 지원 범위
# 사용: python -m build  →  docker build -t ghcr.io/my-org/cc-hello:0.1.0 .
FROM python:3.12-slim
COPY dist/*.whl /tmp/
RUN pip install --no-cache-dir /tmp/*.whl && rm /tmp/*.whl
ENTRYPOINT ["cc-hello"]
