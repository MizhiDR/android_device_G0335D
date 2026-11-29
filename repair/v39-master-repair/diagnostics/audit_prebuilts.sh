#!/usr/bin/env bash
# Read-only audit for extracted Android system/vendor partitions or a ROM source tree.
# Usage: ./audit_prebuilts.sh ROOT [REPORT]
set -u
ROOT="${1:-.}"
report="${2:-prebuilt_audit.txt}"
fail=0
: > "$report"
check_file() {
  local label="$1" rel="$2"
  if [ -f "$ROOT/$rel" ]; then printf 'OK   %-34s %s\n' "$label" "$rel" | tee -a "$report"
  else printf 'MISS %-34s %s\n' "$label" "$rel" | tee -a "$report"; fail=1; fi
}
check_dex() {
  local label="$1" rel="$2"
  if [ ! -f "$ROOT/$rel" ]; then printf 'MISS %-34s %s (APK/JAR absent)\n' "$label" "$rel" | tee -a "$report"; fail=1; return; fi
  if command -v unzip >/dev/null 2>&1 && unzip -l "$ROOT/$rel" 2>/dev/null | grep -Eq 'classes([0-9]*)\.dex'; then
    printf 'OK   %-34s %s (DEX present)\n' "$label" "$rel" | tee -a "$report"
  else
    printf 'WARN %-34s %s (no DEX entry; verify artifact/preopt pairing)\n' "$label" "$rel" | tee -a "$report"; fail=1
  fi
}
# Paths may differ between ROM trees; adjust to the actual image layout.
check_dex 'Tether service APK' 'system/priv-app/QtiTetherService/QtiTetherService.apk'
check_dex 'DPM service APK' 'system/priv-app/dpmserviceapp/dpmserviceapp.apk'
check_dex 'Data status APK' 'system/priv-app/datastatusnotification/datastatusnotification.apk'
check_dex 'eMBMS APK' 'system/app/embms/embms.apk'
check_dex 'Fast dormancy APK' 'system/app/fastdormancy/fastdormancy.apk'
check_dex 'QCRIL message tunnel APK' 'system/app/qcrilmsgtunnel/qcrilmsgtunnel.apk'
check_file 'Goodix secure trustlet MDT' 'system/etc/firmware/goodixfp.mdt'
check_file 'IMS APK (verify path)' 'system/app/ims/ims.apk'
check_file 'Wi-Fi module (verify path)' 'system/lib/modules/qca_cld/qca_cld_wlan.ko'
check_file 'Bluetooth HIDL base (64-bit)' 'system/lib64/android.hidl.base@1.0.so'
check_file 'Bluetooth HIDL base (32-bit)' 'system/lib/android.hidl.base@1.0.so'
printf '\nAudit report: %s\n' "$report"
if [ "$fail" -ne 0 ]; then echo 'AUDIT RESULT: discrepancies found; no proprietary files were substituted.'; exit 2; fi
echo 'AUDIT RESULT: paths exist; runtime compatibility is not established.'
