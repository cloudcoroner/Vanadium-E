#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-only
# Prints the Chromium version this checkout is based on, e.g. 158.0.8127.107.
# Older Vanadium kept it in args.gn (android_default_version_name); current Vanadium only records it in commit subjects:
# "Update to 158.0.8127.107" and "Update/port patches for 158.0.8127.107.0" (the Vanadium release, with a trailing .0).
# Use whichever of those is newest in the history, since an update does not always include both.
set -o errexit -o nounset -o pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
v=$(sed -n 's/^android_default_version_name = "\(.*\)"/\1/p' "$root/args.gn" 2>/dev/null | head -1)
if [[ -z $v ]]; then
    v=$(git -C "$root" log -1 --format=%s -E --grep='^Update( to|/port patches for) [0-9]+(\.[0-9]+){3}(\.0)?$' \
        | sed -E 's/^Update( to|\/port patches for) ([0-9]+(\.[0-9]+){3})(\.0)?$/\2/')
fi
[[ $v =~ ^[0-9]+(\.[0-9]+){3}$ ]] || { echo "could not determine the Chromium version (no android_default_version_name in args.gn and no 'Update to <version>' commit in history; is this a shallow clone?)" >&2; exit 1; }
echo "$v"
