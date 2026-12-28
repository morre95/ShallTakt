#!/usr/bin/env bash
# Checks the SSH layer against real servers.
#
# Starts a temporary sshd that only listens on 127.0.0.1, only accepts keys
# made for this run, and runs a small fixed script instead of a login shell.
# A second server, tool/ssh_login_server.py, takes passwords and one-time codes.
# Everything is removed afterwards. Needs OpenSSH and the Python packages in
# tool/requirements.txt, but no root. An emulator only uses OpenSSH.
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
servers=()

cleanup() {
  ((${#servers[@]})) && kill "${servers[@]}" 2>/dev/null || true
  # By its path, so that it can never be the tmux this script was started in.
  tmux -S "$work/tmux-$(id -u)/default" kill-server 2>/dev/null || true
  rm -rf "$work"
}
trap cleanup EXIT

wait_for_port() {
  for _ in {1..50}; do
    (exec 3<>"/dev/tcp/127.0.0.1/$1") 2>/dev/null && return
    sleep 0.1
  done
  echo "Nothing answers on port $1. The server did not start." >&2
  return 1
}

python=$project/.venv/bin/python
[[ -x $python ]] || python=python3
if [[ -z $emulator ]] && ! "$python" -c 'import asyncssh' 2>/dev/null; then
  echo "asyncssh is missing. See Setup in docs/DEVELOPMENT.md." >&2
  exit 69
fi

make_key() { ssh-keygen -q -C "shelltakt check" -f "$work/$1" -N "$2" "${@:3}"; }
make_key host '' -t ed25519
make_key ed25519 '' -t ed25519
make_key encrypted 'correct horse' -t ed25519
make_key rsa '' -t rsa -b 3072
make_key rsa_pem '' -t rsa -b 3072 -m PEM
make_key ecdsa '' -t ecdsa
make_key stranger '' -t ed25519
cat "$work"/{ed25519,encrypted,rsa,rsa_pem,ecdsa}.pub >"$work/authorized_keys"

for sftp_server in /usr/lib/{ssh,openssh}/sftp-server /usr/libexec/{,openssh/}sftp-server; do
  [[ -x $sftp_server ]] && break
done
[[ -x $sftp_server ]] || { echo "OpenSSH's sftp-server is missing." >&2; exit 69; }
mkdir "$work/files"
# tmux 3.8 has the mouse on unless told otherwise. Older servers have it off.
echo 'set -g mouse off' >"$work/.tmux.conf"

# Runs instead of whatever the client asks for, unless that is SFTP.
cat >"$work/shell.sh" <<'SHELL'
#!/bin/sh
case $SSH_ORIGINAL_COMMAND in
  # A test can turn off what other servers lack.
  */sftp-server*) exec $SSH_ORIGINAL_COMMAND $(cat "${0%/*}/sftp_options" 2>/dev/null) ;;
  # The app's own command, in a tmux apart from the user's, on a server that does
  # not say which letters it can show. This script is the shell inside it too.
  *'exec tmux '*)
    command=$SSH_ORIGINAL_COMMAND
    unset SSH_ORIGINAL_COMMAND LANG LC_ALL LC_CTYPE XDG_CONFIG_HOME
    export SHELL="$0" HOME="${0%/*}" TMUX_TMPDIR="${0%/*}"
    exec sh -c "$command"
    ;;
esac
echo ready
while printf 'check$ ' && IFS= read -r line; do
  case $line in
    size) stty size ;;
    term) echo "$TERM" ;;
    long) seq 1 5000 ;;
    'echo '*) printf '%s\n' "${line#echo }" ;;
    fail) exit 3 ;;
    drop) kill "$PPID" ;;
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
Subsystem sftp $sftp_server -d $work/files
LogLevel ERROR
CONFIG

"$(command -v sshd)" -D -e -f "$work/sshd_config" &
servers+=($!)
wait_for_port "$port"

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

export SSH_LOGIN_PORT=$((port + 1)) SSH_LOGIN_PASSWORD='made up' SSH_LOGIN_CODE=123456
"$python" -B tool/ssh_login_server.py "$work/host" "$work/ed25519.pub" &
servers+=($!)
wait_for_port "$SSH_LOGIN_PORT"

SSH_CHECK_DIR=$work SSH_CHECK_PORT=$port SSH_CHECK_USER=$(id -un) \
  flutter test --timeout 30s test_ssh "$@"
