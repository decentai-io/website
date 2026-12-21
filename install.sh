#!/bin/sh
# DecentAI's installer for a Linux host (docs/10-deployment/02-the-decentai-command.md). It prepares the host, and
# puts the `decentai` command on it:
#
#     curl -fsSL https://decentai.io/install.sh | sudo sh
#     curl -fsSL https://decentai.io/install.sh | sudo DECENTAI_VERSION=2.2.0 sh
#
# Then `decentai install …` makes a deployment on this host, or `decentai add <kind> --from …` adds a node of one.
#
# What it does, and nothing more:
#   1. Docker: installed from the distribution's own packages where there is none, and started.
#   2. The image: fetched.
#   3. AppArmor, where the host has it: the sandbox's profile is loaded, and kept for every start of the host.
#   4. The command: /usr/local/bin/decentai, which runs the same command in the image, with this host's Docker.
#      /etc/decentai/image says which image; `decentai upgrade` changes it.
#
# It can be run again: each step is done only where it isn't done yet, and the image is set to the version asked.
set -eu

VERSION=${DECENTAI_VERSION:-2.2.0}
IMAGE=${DECENTAI_IMAGE:-ghcr.io/decentai-io/decentai:$VERSION}

say() { printf '%s\n' "$*"; }
fail() { printf 'install.sh: %s\n' "$*" >&2; exit 1; }

[ "$(id -u)" = 0 ] || fail "run it as root: curl -fsSL https://decentai.io/install.sh | sudo sh"
[ "$(uname -s)" = Linux ] || fail "this is for Linux. On Windows or macOS, run Docker Desktop, and see the guide."
case "$(uname -m)" in
  x86_64|amd64|aarch64|arm64) ;;
  *) fail "DecentAI runs on x86_64 and arm64, and this host is $(uname -m)" ;;
esac

say "1. Docker"
if ! command -v docker >/dev/null 2>&1; then
  if command -v apt-get >/dev/null 2>&1; then
    apt-get update -q && DEBIAN_FRONTEND=noninteractive apt-get install -y -q docker.io
  elif command -v dnf >/dev/null 2>&1; then
    dnf install -y -q docker
  elif command -v yum >/dev/null 2>&1; then
    yum install -y -q docker
  else
    fail "Docker isn't here, and this distribution's packages aren't known: install Docker, and run this again"
  fi
fi
if command -v systemctl >/dev/null 2>&1; then
  systemctl enable --now docker >/dev/null 2>&1 || true
fi
docker version --format '   Docker {{.Server.Version}}' || fail "Docker doesn't answer: start it, and run this again"
[ "$(docker info --format '{{.CgroupVersion}}')" = 2 ] || say "   Note: cgroup v2 isn't on, and a sandbox needs it."

say "2. The image: $IMAGE"
docker pull -q "$IMAGE" >/dev/null || fail "$IMAGE can't be fetched"

say "3. AppArmor"
APPARMOR=""
if [ "$(cat /sys/module/apparmor/parameters/enabled 2>/dev/null)" = Y ] && command -v apparmor_parser >/dev/null 2>&1; then
  mkdir -p /etc/apparmor.d
  docker run --rm --entrypoint cat "$IMAGE" /opt/decentai/host/decentai-sandbox.apparmor \
    > /etc/apparmor.d/decentai-sandbox
  apparmor_parser -r /etc/apparmor.d/decentai-sandbox
  APPARMOR=decentai-sandbox
  say "   the sandbox's profile is loaded"
else
  say "   this host has none: nothing to load"
fi

say "4. The command: /usr/local/bin/decentai"
mkdir -p /etc/decentai
printf '%s\n' "$IMAGE" > /etc/decentai/image
printf '%s\n' "$APPARMOR" > /etc/decentai/apparmor
cat > /usr/local/bin/decentai <<'COMMAND'
#!/bin/sh
# decentai: DecentAI's command on this host (docs/10-deployment/02-the-decentai-command.md). It runs the same command
# in the image that /etc/decentai/image names, as root, with this host's Docker and network, and the directory it is
# run from, so that a file it is given, or one it writes for you, is found there.
IMAGE=$(cat /etc/decentai/image)
TERMINAL=""
[ -t 0 ] && [ -t 1 ] && TERMINAL=-t
exec docker run --rm -i $TERMINAL --user 0 --network host \
  -v /var/run/docker.sock:/var/run/docker.sock -v /etc/decentai:/etc/decentai -v "$PWD":/here -w /here \
  -e DECENTAI_HERE="$PWD" -e DECENTAI_IMAGE="$IMAGE" -e DECENTAI_APPARMOR="$(cat /etc/decentai/apparmor 2>/dev/null)" \
  ${DECENTAI_ADDRESS:+-e DECENTAI_ADDRESS} ${DECENTAI_ROOTS_PASSPHRASE:+-e DECENTAI_ROOTS_PASSPHRASE} \
  --entrypoint decentai "$IMAGE" "$@"
COMMAND
chmod 755 /usr/local/bin/decentai

say ""
say "DecentAI is ready on this host. Next:"
say "   a new deployment here:     decentai install --domain <its domain> --email <your email>"
say "   a node of one, here:       decentai add <kind> --from <a join text, or a store>"
