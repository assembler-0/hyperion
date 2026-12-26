#!/bin/sh
# Our changes to Hercules, one patch file for each, on top of the official
# source. Git holds that source unchanged, so an update never conflicts with us.
#
#   affine/patches.sh apply          put our changes into the source
#   affine/patches.sh remove         take them out again
#   affine/patches.sh update         get our newest patches and the newest official
#                                    source, and apply them
#   affine/patches.sh save NAME [NEW FILE...]
#                                    make a new patch of what you have changed since
set -eu
cd "$(dirname "$0")/.."
official=https://github.com/SDL-Hercules-390/hyperion
index=$(mktemp)
trap 'rm -f "$index"' EXIT
# The patches that are in the source now, as one.
applied=$(git rev-parse --git-path affine-applied)

# Git on a private index, so that the real one never changes.
on_index() { GIT_INDEX_FILE=$index git "$@"; }

stop() { echo "patches.sh: $*" >&2; exit 1; }

# Put the official source with all our patches into the private index.
prepare() {
    on_index read-tree HEAD
    for patch in affine/patches/*.patch; do
        on_index apply --cached --whitespace=nowarn "$patch" ||
            stop "$patch does not fit the official source any more. Nothing was changed."
    done
}

is_official() { git diff --quiet HEAD -- . ':!affine'; }
is_patched() { on_index diff --quiet -- . ':!affine'; }
ours() { on_index diff --cached --binary HEAD -- . ':!affine'; }

# Put the official source with the patches that are in it now into the private
# index: they may be older than those in affine/patches.
prepare_applied() {
    [ -f "$applied" ] || { prepare; return; }
    on_index read-tree HEAD
    on_index apply --cached --whitespace=nowarn "$applied" || stop "cannot tell which patches are in"
}

apply() {
    prepare
    if is_patched; then
        ours >"$applied"
        echo "Our changes are in already."
        return
    fi
    if ! is_official; then
        remove
        prepare
    fi
    ours >"$applied"
    git apply --whitespace=nowarn "$applied"
    echo "Our changes are in."
}

remove() {
    if is_official; then
        rm -f "$applied"
        echo "The source is the official one."
        return
    fi
    prepare_applied
    is_patched || stop "you changed more than the patches do. Keep it with: affine/patches.sh save NAME"
    ours | git apply -R --whitespace=nowarn
    rm -f "$applied"
    echo "Our changes are out."
}

case "${1:-}" in
apply) apply ;;
remove) remove ;;
update)
    remove
    git pull --no-rebase --no-edit
    git remote get-url upstream >/dev/null 2>&1 || git remote add upstream "$official"
    git fetch upstream
    git merge --no-edit upstream/develop
    rm -f "$index"
    exec affine/patches.sh apply
    ;;
save)
    [ -n "${2:-}" ] || stop "give the patch a name"
    name=$2
    shift 2
    prepare_applied
    [ $# -eq 0 ] || on_index add -N -- "$@"
    is_patched && stop "nothing has changed since the patches were applied"
    last=$(ls affine/patches | sed -n 's/^\([0-9]*\)-.*\.patch$/\1/p' | sort -n | tail -1)
    number=$(printf '%04d' $(($(echo "$last" | sed 's/^0*//') + 1)))
    file=affine/patches/$number-$name.patch
    { echo "$name"; echo; on_index diff --binary -- . ':!affine'; } >"$file"
    prepare
    ours >"$applied"
    echo "Saved as $file"
    ;;
*) sed -n '2,/^set/p' "$0" | sed '$d; s/^# \{0,1\}//'; exit 1 ;;
esac
