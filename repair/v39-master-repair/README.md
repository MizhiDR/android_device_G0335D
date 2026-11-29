# G0335D master repair branch

Log-grounded repair audit, a defensive Zygote GID patch, and subsequent post-patch runtime findings.

- [MASTER_FIX.md](MASTER_FIX.md): original v39 findings, evidence, cautions and test plan.
- [AFTER_LOG_REVIEW.md](AFTER_LOG_REVIEW.md): follow-up `after.txt` findings — confirmed boot completion, active GID guard, Bluetooth startup progress, Qualcomm Java payload crashes, Goodix TEE payload absence, Wi-Fi supplicant/HAL loop and IMS package scan failure.
- [V40_LOG_ANALYSIS.md](V40_LOG_ANALYSIS.md): v40-specific initial diagnosis.
- [Framework patch](patches/frameworks_base/0001-Zygote-filter-invalid-supplementary-gids.patch): defensive filter for the fatal negative supplementary-GID `setgroups(EINVAL)` path.
- [Log signature scanner](diagnostics/scan_logs.sh): quick scanner for new captures.

**Status:** This branch contains diagnostic documentation and a defensive framework patch. It is not a compiled ROM and has not been flashed or hardware-acceptance tested. The remaining service/package and hardware issues are documented, not falsely marked fixed.


- [Prebuilt audit helper](diagnostics/audit_prebuilts.sh): read-only check for expected Qualcomm APK DEX entries and key vendor/system payload paths from the after.txt diagnosis. Path assumptions are documented; it does not modify files.


- [v40 source packaging repair](V40_SOURCE_REPAIR.md): mandatory Qualcomm Java prebuilts correction based on after.txt.
