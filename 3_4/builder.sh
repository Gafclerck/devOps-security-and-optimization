#!/bin/sh
set -eu

if [ "$#" -ne 2 ]; then
  echo "Usage: ./builder.sh <github-repo> <docker-image>" >&2
  exit 1
fi

GITHUB_REPO="$1"
DOCKER_IMAGE="$2"

WORK_DIR="$(mktemp -d)"
CLONE_DIR="$WORK_DIR/repo"

cleanup() {
  rm -rf "$WORK_DIR"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

git clone "https://github.com/${GITHUB_REPO%.git}.git" "$CLONE_DIR"

docker build -t "$DOCKER_IMAGE" "$CLONE_DIR"

docker login -u $DOCKER_USER -p $DOCKER_PWD
docker push "$DOCKER_IMAGE"
