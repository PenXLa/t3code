#!/bin/sh
# Run as the development user inside the devcontainer, never on the host.
set -eu

: "${HOME:?HOME must be set}"
devcontainer_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
user_home_dir=$(CDPATH= cd -- "$HOME" && pwd -P)
mkdir -p -- "$devcontainer_dir/data"
persistent_dir=$(CDPATH= cd -- "$devcontainer_dir/data" && pwd -P)

# Reject layouts where replacing a home directory would delete persisted data.
if [ "$persistent_dir" = "$user_home_dir" ]; then
    printf '%s\n' 'The persistence directory must differ from HOME.' >&2
    exit 1
fi
for entry in .cache .codex .local .ssh; do
    case "$persistent_dir/" in
        "$user_home_dir/$entry/"*)
            printf 'Persistence directory is inside %s/%s.\n' "$user_home_dir" "$entry" >&2
            exit 1
            ;;
    esac
done

for entry in .cache .codex .local .ssh; do
    mkdir -p -- "$persistent_dir/$entry"
done

for entry in .cache .codex .local .ssh; do
    if [ -L "$user_home_dir/$entry" ] && [ "$(readlink -f -- "$user_home_dir/$entry")" = "$persistent_dir/$entry" ]; then
        continue
    fi
    if [ -d "$user_home_dir/$entry" ]; then
        cp -an -- "$user_home_dir/$entry/." "$persistent_dir/$entry/"
    fi
    rm -rf -- "$user_home_dir/$entry"
    ln -s -- "$persistent_dir/$entry" "$user_home_dir/$entry"
done
chmod 700 -- "$persistent_dir/.ssh"
