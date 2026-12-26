#!/bin/sh
# Apply the local AOSP-side patches that back the g0335d bring-up.
# They cannot live in this device tree because they touch build/make, Dialer and
# opt/telephony, so they are kept here and re-applied after a repo sync.
#
# Usage:  sh device/gree/g0335d/patches/apply_local_patches.sh
# Idempotent: patches that are already applied are skipped.

set -e

HERE=$(cd "$(dirname "$0")" && pwd)
TOP=$(cd "$HERE/../../../.." && pwd)

apply() {
    repo="$1"
    patch="$2"
    cd "$TOP/$repo"
    if git apply --reverse --check "$HERE/local/$patch" >/dev/null 2>&1; then
        echo "already applied: $repo/$patch"
    elif git apply --check "$HERE/local/$patch" >/dev/null 2>&1; then
        git apply "$HERE/local/$patch"
        echo "applied:         $repo/$patch"
    else
        echo "FAILED: $repo/$patch does not apply cleanly (tree changed?)" >&2
        exit 1
    fi
}

apply build/make                0001-build-apk-ship-java-resources.patch
apply packages/apps/Dialer      0002-dialer-ship-libphonenumber-geodata.patch
apply frameworks/opt/telephony  0003-telephony-default-data-subscription.patch
apply frameworks/base           0004-services-domestic-captive-portal.patch
apply packages/apps/SetupWizard 0005-setupwizard-receiver-guard.patch
apply frameworks/base           0006-framework-res-allow-overlay-extra-resources.patch
apply vendor/gree/g0335d        0007-vendor-ship-location-dr-blobs.patch
apply hardware/interfaces       0008-ir-match-gree-remoteir-ids.patch
apply frameworks/opt/net/wifi   0009-frameworks-wifi-in-kernel-builtin-driver.patch

apply hardware/interfaces       0010-hardware-interfaces-fingerprint-binder-thread-pool.patch
echo "all local patches in place"
