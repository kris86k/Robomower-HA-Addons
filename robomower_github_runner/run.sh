#!/usr/bin/env bash
set -Eeuo pipefail

CONFIG_PATH=/data
RUNNER_DIR="${CONFIG_PATH}/actions-runner"
OPTIONS=/data/options.json

if [[ ! -f "$OPTIONS" ]]; then
  echo "Brak /data/options.json"
  exit 1
fi

REPOSITORY_URL="$(jq -r '.repository_url' "$OPTIONS")"
RUNNER_NAME="$(jq -r '.runner_name' "$OPTIONS")"
RUNNER_LABELS="$(jq -r '.runner_labels' "$OPTIONS")"
REGISTRATION_TOKEN="$(jq -r '.registration_token' "$OPTIONS")"

if [[ "$REPOSITORY_URL" != "https://github.com/kris86k/RobomowerRTK" ]]; then
  echo "Dozwolone jest wyłącznie repozytorium https://github.com/kris86k/RobomowerRTK"
  exit 1
fi

mkdir -p "$RUNNER_DIR"

if [[ ! -x "$RUNNER_DIR/run.sh" ]]; then
  echo "Pobieranie aktualnego GitHub Actions Runner..."
  RELEASE_JSON="$(curl -fsSL https://api.github.com/repos/actions/runner/releases/latest)"
  VERSION="$(echo "$RELEASE_JSON" | jq -r '.tag_name | ltrimstr("v")')"
  ASSET_URL="https://github.com/actions/runner/releases/download/v${VERSION}/actions-runner-linux-x64-${VERSION}.tar.gz"
  curl -fL "$ASSET_URL" -o /tmp/actions-runner.tar.gz
  tar -xzf /tmp/actions-runner.tar.gz -C "$RUNNER_DIR"
  rm -f /tmp/actions-runner.tar.gz
fi

if [[ ! -f "$RUNNER_DIR/.runner" ]]; then
  if [[ -z "$REGISTRATION_TOKEN" || "$REGISTRATION_TOKEN" == "null" ]]; then
    echo "Runner nie jest zarejestrowany. Wygeneruj token w GitHub > Settings > Actions > Runners > New self-hosted runner i wklej go w konfiguracji dodatku."
    exit 1
  fi
  echo "Rejestrowanie runnera w repozytorium..."
  "$RUNNER_DIR/config.sh" \
    --url "$REPOSITORY_URL" \
    --token "$REGISTRATION_TOKEN" \
    --name "$RUNNER_NAME" \
    --labels "$RUNNER_LABELS" \
    --work "_work" \
    --unattended \
    --replace
fi

echo "Runner aktywny: $RUNNER_NAME"
cd "$RUNNER_DIR"
exec ./run.sh
