# v40 source-tree repair: mandatory Qualcomm Java prebuilts

## Evidence from after.txt

These nine Qualcomm payload entries in proprietary-files-qc.txt were marked optional (leading '-') even though runtime tries to load their classes:

- priv-app/dpmserviceapp/dpmserviceapp.apk
- priv-app/QtiTetherService/QtiTetherService.apk
- app/datastatusnotification/datastatusnotification.apk
- app/embms/embms.apk
- app/fastdormancy/fastdormancy.apk
- priv-app/qcrilmsgtunnel/qcrilmsgtunnel.apk
- vendor/app/ims/ims.apk
- framework/qcrilhook.jar
- priv-app/com.qualcomm.location/com.qualcomm.location.apk

## Applied source change

Removed the optional marker for the above entries in proprietary-files-qc.txt, making extraction required. This prevents these blobs from silently being omitted; missing blobs now fail at extraction/build time.

**Important:** This is a packaging fix, not a claim the proprietary contents are compatible. after.txt also showed absent DEX classes/original dex payloads. Mandatory extraction will not cure mismatched APK/JAR/OAT/VDEX contents; the blob set must come from a coherent stock firmware version.

## Verification plan

1. Re-extract proprietary files from the correct G0335D stock firmware.
2. Confirm every required blob exists.
3. Inspect APK/JAR DEX entries and verify OAT/VDEX artifacts match the same package builds.
4. Build and inspect PackageManager/ART boot errors.
5. Test data, tethering, IMS and telephony functionality.

## Not yet source-fixed

- Goodix TEE trustlet goodixfp.mdt is missing at the path reported in the logs. I did not add a speculative trustlet path or substitute firmware.
- Wi-Fi HAL/supplicant/CLD80211 handoff and restart loop remain unresolved; needs matching QCA driver/vendor stack review.
- No full build or device validation has been performed.
