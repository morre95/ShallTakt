#!/usr/bin/env bash
# Checks the SSH layer against a real OpenSSH server.
#
# Starts a temporary sshd that only listens on 127.0.0.1, only accepts keys
# made for this run, and runs a small fixed script instead of a login shell.
# Everything is removed afterwards. Needs OpenSSH, but no root.
#
#   tool/ssh_check.sh                           from this computer
#   tool/ssh_check.sh --emulator emulator-5554  from the app on an emulator
set -euo pipefail

emulator=
if [[ ${1:-} == --emulator ]]; then
  emulator=${2:?which emulator? See: flutter devices}
  shift 2
fi

project=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
port=${SSH_CHECK_PORT:-$((20000 + RANDOM % 20000))}
server=

cleanup() {
  [[ -n $server ]] && kill "$server" 2>/dev/null || true
  rm -rf "$work"
}
trap cleanup EXIT

make_key() { ssh-keygen -q -C "shelltakt check" -f "$work/$1" -N "$2" "${@:3}"; }
make_key host '' -t ed25519
make_key ed25519 '' -t ed25519
make_key encrypted 'correct horse' -t ed25519
make_key rsa '' -t rsa -b 3072
make_key rsa_pem '' -t rsa -b 3072 -m PEM
make_key ecdsa '' -t ecdsa
make_key stranger '' -t ed25519
cat "$work"/{ed25519,encrypted,rsa,rsa_pem,ecdsa}.pub >"$work/authorized_keys"

cat >"$work/shell.sh" <<'SHELL'
#!/bin/sh
echo ready
while printf 'check$ ' && IFS= read -r line; do
  case $line in
    size) stty size ;;
    term) echo "$TERM" ;;
    long) seq 1 5000 ;;
    'echo '*) printf '%s\n' "${line#echo }" ;;
    fail) exit 3 ;;
    exit) exit 0 ;;
    *) echo "unknown: $line" ;;
  esac
done
SHELL
chmod 700 "$work/shell.sh"

cat >"$work/sshd_config" <<CONFIG
ListenAddress 127.0.0.1
Port $port
HostKey $work/host
PidFile none
AuthorizedKeysFile $work/authorized_keys
AuthenticationMethods publickey
PasswordAuthentication no
KbdInteractiveAuthentication no
UsePAM no
StrictModes no
AllowUsers $(id -un)
DisableForwarding yes
PermitUserRC no
ForceCommand $work/shell.sh
LogLevel ERROR
CONFIG

"$(command -v sshd)" -D -e -f "$work/sshd_config" &
server=$!
for _ in {1..50}; do
  (exec 3<>"/dev/tcp/127.0.0.1/$port") 2>/dev/null && break
  sleep 0.1
done

cd "$project"
if [[ -n $emulator ]]; then
  # The key ends up in the test build. It opens nothing once sshd has stopped.
  flutter test integration_test/ssh_test.dart -d "$emulator" --timeout 90s \
    --dart-define=SSH_CHECK_PORT="$port" \
    --dart-define=SSH_CHECK_USER="$(id -un)" \
    --dart-define=SSH_CHECK_KEY="$(base64 -w0 "$work/ed25519")" \
    --dart-define=SSH_CHECK_FINGERPRINT="$(ssh-keygen -lf "$work/host.pub" | cut -d' ' -f2)" \
    "$@"
  exit
fi
SSH_CHECK_DIR=$work SSH_CHECK_PORT=$port SSH_CHECK_USER=$(id -un) \
  flutter test --timeout 30s test_ssh "$@"
