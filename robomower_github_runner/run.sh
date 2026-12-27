#!/usr/bin/env bash
set -Eeuo pipefail

CONFIG_PATH=/data
RUNNER_DIR="${CONFIG_PATH}/actions-runner"
OPTIONS=/data/options.json
RUNNER_USER=gha-runner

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
  if [[ -z "$VERSION" || "$VERSION" == "null" ]]; then
    echo "Nie udało się ustalić wersji GitHub Actions Runner."
    exit 1
  fi
  ASSET_URL="https://github.com/actions/runner/releases/download/v${VERSION}/actions-runner-linux-x64-${VERSION}.tar.gz"
  curl --fail --location --show-error "$ASSET_URL" -o /tmp/actions-runner.tar.gz
  tar -xzf /tmp/actions-runner.tar.gz -C "$RUNNER_DIR"
  rm -f /tmp/actions-runner.tar.gz
fi

# GitHub Actions Runner celowo odmawia pracy jako root.
# Kontener startuje jako root, ale rejestracja i proces runnera działają
# pod dedykowanym, nieuprzywilejowanym użytkownikiem.
if ! id "$RUNNER_USER" >/dev/null 2>&1; then
  useradd --system --home-dir "$RUNNER_DIR" --no-create-home --shell /usr/sbin/nologin "$RUNNER_USER"
fi
chown -R "$RUNNER_USER":"$RUNNER_USER" "$RUNNER_DIR"

if [[ ! -f "$RUNNER_DIR/.runner" ]]; then
  if [[ -z "$REGISTRATION_TOKEN" || "$REGISTRATION_TOKEN" == "null" ]]; then
    echo "Runner nie jest zarejestrowany. Wygeneruj token w GitHub > Settings > Actions > Runners > New self-hosted runner i wklej go w konfiguracji dodatku."
    exit 1
  fi
  echo "Rejestrowanie runnera w repozytorium..."
  (
    cd "$RUNNER_DIR"
    runuser -u "$RUNNER_USER" -- env HOME="$RUNNER_DIR" ./config.sh \
      --url "$REPOSITORY_URL" \
      --token "$REGISTRATION_TOKEN" \
      --name "$RUNNER_NAME" \
      --labels "$RUNNER_LABELS" \
      --work "_work" \
      --unattended \
      --replace
  )
fi

echo "Runner aktywny: $RUNNER_NAME"
cd "$RUNNER_DIR"
exec runuser -u "$RUNNER_USER" -- env HOME="$RUNNER_DIR" ./run.sh
