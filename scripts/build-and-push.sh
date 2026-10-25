#!/usr/bin/env bash
# Build the application image and push it to a container registry.
# Usage:
#   docker login ghcr.io
#   ./scripts/build-and-push.sh ghcr.io/<user>/sber-devops-app 1.0.0

set -euo pipefail

if [[ $# -lt 1 || $# -gt 2 ]]; then
  echo "Usage: $0 <registry/image> [tag]" >&2
  exit 2
fi

IMAGE="$1"
TAG="${2:-1.0.0}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

docker build --target runtime -t "${IMAGE}:${TAG}" "${ROOT}"
docker push "${IMAGE}:${TAG}"

echo "Pushed ${IMAGE}:${TAG}"
