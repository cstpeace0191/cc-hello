#!/usr/bin/env bash
# 5단계(④): GCP Artifact Registry Python 저장소 — 이름만으로 pip install (사내 비공개 배포)
# 전제: gcloud 로그인 완료, Artifact Registry API 활성화, dist/ 빌드 완료
set -euo pipefail
PROJECT=my-project
REGION=asia-northeast3
REPO=py-repo

gcloud artifacts repositories create "$REPO" \
  --repository-format=python --location="$REGION" --project="$PROJECT" || true

pip install twine keyrings.google-artifactregistry-auth    # gcloud 자격 증명을 pip/twine이 사용
twine upload --repository-url "https://$REGION-python.pkg.dev/$PROJECT/$REPO/" dist/*

pip install --index-url "https://$REGION-python.pkg.dev/$PROJECT/$REPO/simple/" cc-hello

gcloud artifacts packages list --repository="$REPO" --location="$REGION" --project="$PROJECT"
gcloud artifacts versions list --package=cc-hello --repository="$REPO" --location="$REGION" --project="$PROJECT"
