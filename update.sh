#!/bin/sh
set -eu

# Pull --no-secrets out of the arguments, wherever it appears
COPY_SECRETS=1
for arg; do
    shift
    if [ "$arg" = "--no-secrets" ]; then
        COPY_SECRETS=0
    else
        set -- "$@" "$arg"
    fi
done

# Usage check
if [ "$#" -lt 2 ]; then
    printf 'Usage: %s [user@]host switch|test|boot [--no-secrets] [nixos-rebuild options...]\n' "$0" >&2
    printf 'Example: %s cremator@192.168.1.50 test --flake .#my-hostname\n' "$0" >&2
    exit 1
fi

TARGET="$1"
ACTION="$2"
shift 2

case "$ACTION" in
switch | test | boot) ;;
*)
    printf 'Error: action must be switch, test or boot, not "%s".\n' "$ACTION" >&2
    exit 1
    ;;
esac

if [ "$COPY_SECRETS" -eq 1 ]; then
    SOPS_FILE="/persistent/etc/sops/secrets.yaml"

    # Verify the local secrets file can be read
    if [ ! -r "$SOPS_FILE" ]; then
        printf 'Error: %s does not exist or is not readable.\n' "$SOPS_FILE" >&2
        exit 1
    fi

    # Stage the encrypted secrets in a temporary file on the target
    REMOTE_TMP=$(ssh "$TARGET" mktemp)
    cleanup() {
        ssh "$TARGET" "rm -f '$REMOTE_TMP'" || true
    }
    trap cleanup EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM

    ssh "$TARGET" "cat > '$REMOTE_TMP'" <"$SOPS_FILE"

    # Install the secrets before activation so the new system sees them
    printf 'Updating secrets.yaml on %s...\n' "$TARGET"
    ssh -t "$TARGET" "run0 install -m 600 '$REMOTE_TMP' '$SOPS_FILE'"
fi

# Build locally, copy to the target and activate
nixos-rebuild "$ACTION" \
    --target-host "$TARGET" \
    --elevate=run0 \
    --ask-elevate-password \
    "$@"
