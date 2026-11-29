# G0335D Post-repair Log Review — after.txt

Date supplied with the follow-up: 2026-11-29.
Source: user's `after.txt` (5,343 lines). Log clock in the file shows 1970-01-23; treat timestamps as device-clock values, not wall-clock dates.

## Executive result

This boot reaches Android `BOOT_COMPLETE` (ActivityManager sends BOOT_COMPLETE at 01-23 06:07:41.172). The Zygote supplementary-GID workaround is demonstrably present in the running image: multiple processes log `Discarded 1 invalid supplementary GID(s) before setgroups()`, and the former fatal `setgroups failed` signature is absent. This is evidence that the defensive patch is running; it is not evidence that the invalid GID source has been corrected.

Several earlier failures have changed:
- No `CANNOT LINK EXECUTABLE` / missing `android.hidl.base@1.0.so` signature in this log.
- Android Bluetooth AdapterService and GattService connect to BluetoothManagerService. Qualcomm Bluetooth HCI opens `/dev/ttyHS0`, identifies the ROME SoC and reads `/bt_firmware/image/btfw32.tlv`. This proves service/transport and patch-file initialization, not successful pairing or over-the-air operation.
- No `NetworkLocationService` or `ImsServiceAutoboot` ClassNotFoundException in this log. However IMS package scanning is still broken (see below).

## P0 — Qualcomm proprietary Java package set is incomplete/incompatible (confirmed)

Six fatal receiver/app startup exceptions appear around 06:07:41–06:07:42:

1. `.dataservices`: `com.qualcomm.qti.tetherservice.TetherReceiver` missing; dex path includes `ConnectivityExt.jar` and `QtiTetherService.apk`. ART explicitly reports no original dex files for `QtiTetherService.apk`.
2. `.dataservices`: `com.qti.dpmserviceapp.DpmServiceAppReceiver` missing; dex path includes `dpmapi.jar`, `com.qti.dpmframework.jar`, `com.qti.location.sdk.jar`, and `dpmserviceapp.apk`. ART reports no original dex files for the app and `com.qti.location.sdk.jar`.
3. `com.android.phone`: `com.qti.qualcomm.datastatusnotification.BootReceiver` missing; ART reports no original dex files for `qcrilhook.jar` and `datastatusnotification.apk`.
4. `com.qualcomm.embms`: `com.qualcomm.embms.EmbmsBootReceiver` missing; ART reports no original dex files for `qcrilhook.jar` and `embms.apk`.
5. `com.qualcomm.telephony`: `com.qualcomm.fastdormancy.FastDormancyReceiver` missing; ART reports no original dex files for `qcrilhook.jar` and `fastdormancy.apk`.
6. `com.qualcomm.qcrilmsgtunnel`: `com.qualcomm.qcrilmsgtunnel.QcrilMsgTunnelAutoboot` missing; ART reports no original dex files for `qcrilmsgtunnel.apk`.

This is a consistent pattern across multiple Qualcomm APK/JAR payloads, not six unrelated framework bugs. Their expected manifest components are present/being invoked, but the class definitions are not available to the runtime. The likely repair domain is the proprietary system-package payload/preopt pairing and product packaging. Audit each exact APK/JAR plus its matching `oat/arm64` artifacts and package version against one coherent stock G0335D firmware set. Determine whether these are intentionally stripped/preoptimized blobs whose matching OAT/VDEX files were omitted, or APK/JAR builds that do not contain the referenced classes. Do not randomly mix blobs from other Qualcomm builds. Do not hide the issue by disabling receivers wholesale before checking telephony, data, tethering and IMS dependencies.

## P1 — IMS APK is still not being scanned (confirmed)

PackageManager logs:
`Failed to parse /system/app/ims: Missing base APK in /system/app/ims`.
Later `ImsResolver` reports `packageName: null`.

The previous `ImsServiceAutoboot` exception is absent, but IMS itself is not proven fixed. Verify the intended install location and actual APK filename/layout in the built system image, and make the manifest/config match that exact package. Do not move or duplicate it by assumption.

## P1 — Goodix fingerprint secure app missing (confirmed)

The kernel character node is present and opens:
`Open device[/dev/goodix_fp] success`.
The vendor fingerprint process then fails to start its TEE application:
`Cannot open ... /system/etc/firmware/goodixfp.mdt`
and
`Cannot open ... /firmware/image/goodixfp.mdt`,
followed by `Ta start failed`, `OpenSession : -1`, and fingerprint HAL unknown error 1. The service sets `persist.sys.fp.goodix=0` and retries.

The immediate failure is no longer node creation/permissions. It is the missing Goodix secure-world trustlet payload (and any matching companion segments/signature expected by that exact firmware). Recover the matching files from the exact stock device firmware and verify the QSEECom path and permissions. Do not substitute an unrelated trustlet or create dummy files.

## P1 — Wi-Fi supplicant interface startup/restart loop (confirmed)

Compared with the earlier v40 log, `Failed to load WiFi driver` is absent here. The Wi-Fi HAL initializes, `wificond` creates a scanner for interface index 6, and `wpa_supplicant` reports successful process initialization. But initialization does not complete:
- `CLD80211: Could not resolve cld80211 family id` repeats.
- HAL reports GSCAN unsupported / failed capability query.
- `SupplicantStaIfaceHal: initSupplicantStaIface got null iface` and `initializing ISupplicantIfaces failed` repeat.
- The HAL repeatedly fails to unload the driver and deinitialize firmware mode controller; `IWifiEventCallback.onFailure: 9` and `Cannot stop IWifi: 9` appear.
- `rfkill: Cannot open RFKILL control device` appears in wpa_supplicant.
- The optional Wi-Fi offload HIDL service is missing from manifests; `wificond` reports offload HAL unsupported.

The remaining actionable failure is the supplicant/HAL/driver interface handoff and repeated HAL teardown. Verify that the selected `wpa_supplicant` binary, HIDL service implementation, service rc, interface names and driver control path all belong to the same Android 8.1/QCA vendor stack. Check the kernel's registered `cld80211` generic-netlink family and rfkill nodes. Do not infer that Wi-Fi is functional merely because the process initializes or the scanner object is created. Offload support may be optional and should not be treated as the primary failure without device requirements.

## P2 — Bluetooth linker failure appears resolved at service startup level

No prior missing-HIDL-base linker error appears. The Android adapter and GATT services connect; QTI HCI initialization opens the UART and reads the Bluetooth firmware TLV. There is still a missing NV Bluetooth MAC path and the stack falls back to a generated random address. Confirm real Bluetooth discovery, pairing, reconnect and stable address persistence on-device before closing this issue.

## Residual platform/security notes

- SELinux audit denials continue with `permissive=1`. Do not switch to enforcing until the required denials are understood and narrowly addressed; do not globally add allow rules.
- The boot completes, but the Qualcomm Java component failures and Wi-Fi/fingerprint failures mean the image is not feature-complete.
- This file is a log diagnosis. It does not claim source changes, a successful build, flash, or hardware acceptance testing.

## Recommended implementation order

1. Repair Qualcomm framework-JAR/APK + matching oat/vdex packaging as one coherent stock-derived set; validate all six fatal components on first boot.
2. Restore the exact Goodix secure-app firmware payload and validate QSEE session + HAL enrollment/authentication.
3. Repair Wi-Fi supplicant/CLD80211 handoff and HAL stop/start lifecycle; verify scan, connect, DHCP, disconnect/reconnect.
4. Confirm IMS package path and service registration.
5. Verify Bluetooth on actual radio; only then close Bluetooth issue.
6. Trace the source of invalid supplementary GID and replace the defensive filter with a correct mapping fix where possible; retain the filter only as a guarded fallback if justified.
7. Move SELinux to enforcing only after a complete denial audit and targeted policy validation.
