#!/bin/sh
set -eu

if [ "$#" -lt 1 ]; then
    printf 'Usage: %s [user@]host [nixos-rebuild options...]\n' "$0" >&2
    printf 'Example: %s root@192.168.1.50 --flake .#my-hostname switch\n' "$0" >&2
    exit 1
fi

TARGET="$1"
shift

# Default to "switch" if no subcommand is passed in remaining args
HAS_ACTION=0
for arg in "$@"; do
    case "$arg" in
    switch | boot | test | dry-activate | build | build-vm)
        HAS_ACTION=1
        break
        ;;
    esac
done

if [ "$HAS_ACTION" -eq 0 ]; then
    set -- "$@" switch
fi

# Optional: set NIX_SSHOPTS="-p 2222" or USE_REMOTE_SUDO=1 in your environment
SUDO_FLAG=""
if [ "${USE_REMOTE_SUDO:-0}" = "1" ]; then
    SUDO_FLAG="--use-remote-sudo"
fi

nixos-rebuild \
    --target-host "$TARGET" \
    --build-host "$TARGET" \
    $SUDO_FLAG \
    "$@"
