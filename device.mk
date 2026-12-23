# Copyright (C) 2016 The CyanogenMod Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

#
# This file sets variables that control the way modules are built
# thorughout the system. It should not be used to conditionally
# disable makefiles (the proper mechanism to control what gets
# included in a build is to use PRODUCT_PACKAGES in a product
# definition file).
#

$(call inherit-product-if-exists, vendor/gree/g0335d/g0335d-vendor.mk)

# Overlays
DEVICE_PACKAGE_OVERLAYS += $(LOCAL_PATH)/overlay

# Permissions
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.audio.low_latency.xml:system/etc/permissions/android.hardware.audio.low_latency.xml \
    frameworks/native/data/etc/android.hardware.audio.pro.xml:system/etc/permissions/android.hardware.audio.pro.xml \
    frameworks/native/data/etc/android.hardware.bluetooth_le.xml:system/etc/permissions/android.hardware.bluetooth_le.xml \
    frameworks/native/data/etc/android.hardware.bluetooth.xml:system/etc/permissions/android.hardware.bluetooth.xml \
    frameworks/native/data/etc/android.hardware.camera.flash-autofocus.xml:system/etc/permissions/android.hardware.camera.flash-autofocus.xml \
    frameworks/native/data/etc/android.hardware.camera.front.xml:system/etc/permissions/android.hardware.camera.front.xml \
    frameworks/native/data/etc/android.hardware.camera.full.xml:system/etc/permissions/android.hardware.camera.full.xml \
    frameworks/native/data/etc/android.hardware.camera.raw.xml:system/etc/permissions/android.hardware.camera.raw.xml \
    frameworks/native/data/etc/android.hardware.fingerprint.xml:system/etc/permissions/android.hardware.fingerprint.xml \
    frameworks/native/data/etc/android.hardware.location.gps.xml:system/etc/permissions/android.hardware.location.gps.xml \
    frameworks/native/data/etc/android.hardware.opengles.aep.xml:system/etc/permissions/android.hardware.opengles.aep.xml \
    frameworks/native/data/etc/android.hardware.sensor.accelerometer.xml:system/etc/permissions/android.hardware.sensor.accelerometer.xml \
    frameworks/native/data/etc/android.hardware.sensor.ambient_temperature.xml:system/etc/permissions/android.hardware.sensor.ambient_temperature.xml \
    frameworks/native/data/etc/android.hardware.sensor.barometer.xml:system/etc/permissions/android.hardware.sensor.barometer.xml \
    frameworks/native/data/etc/android.hardware.sensor.compass.xml:system/etc/permissions/android.hardware.sensor.compass.xml \
    frameworks/native/data/etc/android.hardware.sensor.gyroscope.xml:system/etc/permissions/android.hardware.sensor.gyroscope.xml \
    frameworks/native/data/etc/android.hardware.sensor.hifi_sensors.xml:system/etc/permissions/android.hardware.sensor.hifi_sensors.xml \
    frameworks/native/data/etc/android.hardware.sensor.light.xml:system/etc/permissions/android.hardware.sensor.light.xml \
    frameworks/native/data/etc/android.hardware.sensor.proximity.xml:system/etc/permissions/android.hardware.sensor.proximity.xml \
    frameworks/native/data/etc/android.hardware.sensor.relative_humidity.xml:system/etc/permissions/android.hardware.sensor.relative_humidity.xml \
    frameworks/native/data/etc/android.hardware.sensor.stepcounter.xml:system/etc/permissions/android.hardware.sensor.stepcounter.xml \
    frameworks/native/data/etc/android.hardware.sensor.stepdetector.xml:system/etc/permissions/android.hardware.sensor.stepdetector.xml \
    frameworks/native/data/etc/android.hardware.telephony.cdma.xml:system/etc/permissions/android.hardware.telephony.cdma.xml \
    frameworks/native/data/etc/android.hardware.telephony.gsm.xml:system/etc/permissions/android.hardware.telephony.gsm.xml \
    frameworks/native/data/etc/android.hardware.touchscreen.multitouch.jazzhand.xml:system/etc/permissions/android.hardware.touchscreen.multitouch.jazzhand.xml \
    frameworks/native/data/etc/android.hardware.usb.accessory.xml:system/etc/permissions/android.hardware.usb.accessory.xml \
    frameworks/native/data/etc/android.hardware.usb.host.xml:system/etc/permissions/android.hardware.usb.host.xml \
    frameworks/native/data/etc/android.hardware.wifi.direct.xml:system/etc/permissions/android.hardware.wifi.direct.xml \
    frameworks/native/data/etc/android.hardware.wifi.xml:system/etc/permissions/android.hardware.wifi.xml \
    frameworks/native/data/etc/android.software.midi.xml:system/etc/permissions/android.software.midi.xml \
    frameworks/native/data/etc/android.software.sip.voip.xml:system/etc/permissions/android.software.sip.voip.xml \
    frameworks/native/data/etc/handheld_core_hardware.xml:system/etc/permissions/handheld_core_hardware.xml

# ---- Project Treble 阶段 B：sepolicy split -------------------------------
# config.mk:669 中 PRODUCT_SEPOLICY_SPLIT 默认跟随 PRODUCT_FULL_TREBLE（当前 false）。
# 这里单独覆盖为 true，只点亮四项 requirement 中的这一项；其余三项
# (TREBLE_LINKER_NAMESPACES / ENFORCE_VINTF_MANIFEST / NOTICE_SPLIT) 保持 false，
# 属于阶段 D 的范畴。
# 生效点：
#   1) system/sepolicy/Android.mk:233 —— 不再安装单体 /sepolicy 与
#      vendor_service_contexts；init 走 split 加载路径
#      (/vendor/etc/selinux/precompiled_sepolicy)。
#   2) m4 -D target_full_treble=true —— not_full_treble() 包裹的 allow 被移除，
#      full_treble_only() 包裹的 neverallow 被启用。
PRODUCT_SEPOLICY_SPLIT_OVERRIDE := true

# ---- Project Treble 阶段 C：linker namespaces (VNDK-lite) -----------------
# 四项 requirement 的第二项。config.mk:669 起：PRODUCT_TREBLE_LINKER_NAMESPACES
# 默认跟随 PRODUCT_FULL_TREBLE（false），这里单独覆盖为 true。
# 唯一实际效果（本树）：system/core/rootdir/Android.mk:191 —— 当
#   _enforce_vndk_at_runtime=false（因 BOARD_VNDK_RUNTIME_DISABLE=true）
#   && PRODUCT_TREBLE_LINKER_NAMESPACES=true
# 时把 /system/etc/ld.config.txt 从 ld.config.legacy.txt 换成
#   ld.config.vndk_lite.txt，即真正建立 system/sphal/vndk 命名空间。
# 注意：soong_config 里同名变量 Treble_linker_namespaces 无任何 go 代码消费，
# 不要指望它影响编译期链接，编译期行为由 BOARD_VNDK_VERSION 决定。
PRODUCT_TREBLE_LINKER_NAMESPACES_OVERRIDE := true

# ---- Project Treble 阶段 D：FULL_TREBLE -----------------------------------
# config.mk:669 对 PRODUCT_NOTICE_SPLIT_OVERRIDE 直接 $(error)，所以四项
# requirement 只能靠 PRODUCT_FULL_TREBLE 一次性带出（config.mk:675-681：每个
# requirement 未单独 override 时取 PRODUCT_FULL_TREBLE 的值）。
# 结果：SEPOLICY_SPLIT / TREBLE_LINKER_NAMESPACES / ENFORCE_VINTF_MANIFEST /
# NOTICE_SPLIT 全 true -> main.mk:223 写出 ro.treble.enabled=true。
# 副作用核实：NOTICE_SPLIT 在本树除 config.mk 的 requirement 位外无任何消费点；
# ENFORCE_VINTF_MANIFEST 只在 build/make/target/board/Android.mk:46 传给
# assemble_vintf（该规则仅在定义 DEVICE_MANIFEST_FILE 时生效，本设备不走）。
# 前提：rootdir/etc/manifest.xml 必须带 <sepolicy>29.0</sepolicy>，否则运行时
# checkvintf 判 "Sepolicy version 0.0 doesn't satisify"，init 直接 fatal。
PRODUCT_FULL_TREBLE_OVERRIDE := true

# Device uses high-density artwork where available
PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := xxhdpi

# Device launched with Android 7.1 (API 25)
PRODUCT_PROPERTY_OVERRIDES += \
    ro.product.first_api_level=25

# Boot animation
TARGET_SCREEN_HEIGHT := 2160
TARGET_SCREEN_WIDTH := 1080

# Haters gonna hate..
PRODUCT_CHARACTERISTICS := nosdcard

# Audio
PRODUCT_PACKAGES += \
    libprotobuf_stub_cne \
    audiod \
    audio.a2dp.default \
    audio.primary.msm8996 \
    audio.r_submix.default \
    audio.usb.default \
    libaudio-resampler \
    libqcompostprocbundle \
    libqcomvisualizer \
    libqcomvoiceprocessing \
    libvolumelistener \
    tinymix

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/audio/audio_effects.conf:$(TARGET_COPY_OUT_VENDOR)/etc/audio_effects.conf \
    $(LOCAL_PATH)/audio/audio_output_policy.conf:$(TARGET_COPY_OUT_VENDOR)/etc/audio_output_policy.conf \
    $(LOCAL_PATH)/audio/audio_platform_info.xml:system/etc/audio_platform_info.xml \
    $(LOCAL_PATH)/audio/audio_policy.conf:system/etc/audio_policy.conf \
    $(LOCAL_PATH)/audio/listen_platform_info.xml:system/etc/listen_platform_info.xml \
    $(LOCAL_PATH)/audio/mixer_paths_tasha.xml:system/etc/mixer_paths_tasha.xml \
    $(LOCAL_PATH)/audio/mixer_paths_tasha.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mixer_paths.xml \
    $(LOCAL_PATH)/audio/mixer_paths_tasha.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mixer_paths_tasha.xml \
    $(LOCAL_PATH)/audio/audio_platform_info.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_platform_info.xml \
    $(LOCAL_PATH)/audio/aanc_tuning_mixer.txt:system/etc/aanc_tuning_mixer.txt \
    $(LOCAL_PATH)/audio/sound_trigger_mixer_paths_wcd9330.xml:system/etc/sound_trigger_mixer_paths_wcd9330.xml \
    $(LOCAL_PATH)/audio/sound_trigger_mixer_paths.xml:system/etc/sound_trigger_mixer_paths.xml \
    $(LOCAL_PATH)/audio/sound_trigger_platform_info.xml:system/etc/sound_trigger_platform_info.xml

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/audio/surround_sound_3mic/surround_sound_rec_AZ.cfg:system/etc/surround_sound_3mic/surround_sound_rec_AZ.cfg

# ANT+
PRODUCT_PACKAGES += \
    AntHalService \
    com.dsi.ant.antradio_library \
    libantradio

PRODUCT_COPY_FILES += \
    external/ant-wireless/antradio-library/com.dsi.ant.antradio_library.xml:system/etc/permissions/com.dsi.ant.antradio_library.xml

# Camera
PRODUCT_PACKAGES += \
    Snap

# Camera OIS firmware for the BU63165 actuator on the IMX362 module.
# The stock system image does not ship these, so without them
# module_sensor_actuator_init_calibrate fails with ois_init rc -1 and the
# sensor init_config event never completes.
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/camera/ois/bu63165.prog:system/etc/firmware/bu63165.prog \
    $(LOCAL_PATH)/camera/ois/bu63165.coeff:system/etc/firmware/bu63165.coeff \
    $(LOCAL_PATH)/camera/ois/bu63165.prog:$(TARGET_COPY_OUT_VENDOR)/firmware/bu63165.prog \
    $(LOCAL_PATH)/camera/ois/bu63165.coeff:$(TARGET_COPY_OUT_VENDOR)/firmware/bu63165.coeff

# Display
# 17.1 + TARGET_USES_GRALLOC1：caf display 不再提供 copybit.msm8996。
# gralloc 必须用 8.6 源码：adreno blob 通过 hw_get_module("gralloc") 取 gralloc1
# 模块，缺它 eglInitialize 直接 EGL_BAD_ALLOC（SurfaceFlinger 随后 SIGSEGV）；
# 另外源码 composer / libsdmcore 按 8.6 的 private_handle_t 读 buffer，用 8.1 blob
# gralloc 会导致 handle 布局错位。
PRODUCT_PACKAGES += \
    gralloc.msm8996 \
    hwcomposer.msm8996 \
    android.hardware.graphics.mapper@2.0-impl \
    android.hardware.graphics.allocator@2.0-impl \
    android.hardware.graphics.allocator@2.0-service
# allocator@2.0-service 注册 IAllocator（defaultPassthroughServiceImplementation），
# 内部走 allocator 的 gralloc1-adapter -> gralloc.<board>.so。SF 侧 Gralloc3/Gralloc2
# 拿不到它就 abort 'gralloc-allocator is missing'。
# mapper 是 passthrough HAL（manifest 里已声明 transport=passthrough，
# arch=32+64）：hwservicemanager 懒加载 /vendor/lib{64,}/hw/
# android.hardware.graphics.mapper@2.0-impl.so，dlopen 后调 HIDL_FETCH_IMapper，
# 后者用 GrallocLoader::load() 打开 gralloc.<board>.so（即上面的
# gralloc.msm8996.so）。缺 impl 时 composer 的 ComposerHal 会报
# "failed to get mapper 2.0 service" -> "failed to create composer client"。
# hwcomposer.msm8996 是 caf display 的 HWC2 HAL 模块（sdm/libs/hwc2 源码）。
# 10 的 android.hardware.graphics.composer@2.1-impl 是 passthrough 实现，靠
# HWC2::Device 加载 hwcomposer.<ro.hardware.hwcomposer>.so；缺它 impl 返回
# nullptr -> 服务退出 -> SF 报 "failed to get hwcomposer service" -> abort。
# 注意不能退 fbdev：msm8996 走 SDE/DRM，没有 /dev/fb0（实测 EINVAL）。
# 下面两项原先写在同一个续行列表里，但首行紧跟 "#" 注释行，make 续行拼接后
# 整条都被当成注释，列表实际为空 —— 一直没装上。暂不启用，保持单变量推进。
#    memtrack.msm8996
#    libtinyxml
# liboverlay was removed together with the HWC1 stack in 17.1.

# Display calibration
PRODUCT_PACKAGES += \
    libjni_livedisplay


# Fingerprint sensor (8.1: HIDL service; loads fingerprint.qcom.so,
# which talks to gx_fpd from the vendor repo)
PRODUCT_PACKAGES += \
    android.hardware.biometrics.fingerprint@2.1-service

# fs_config（由 TARGET_FS_CONFIG_GEN 的 config.fs 生成）
PRODUCT_PACKAGES += \
    fs_config_dirs \
    fs_config_files

# FM
PRODUCT_PACKAGES += \
    FMRadio \
    libfmjni \
    qcom.fmradio

# GPS
# [stageJ] gnss service 走 passthrough，需要 android.hardware.gnss@1.0-impl
# 提供 IGnss/default；否则报 Could not get passthrough implementation。
PRODUCT_PACKAGES += \
    gps.msm8996 \
    android.hardware.gnss@1.0-impl \
    libcurl

# [stageJ] mm-pp-dpps（service ppd）NEEDED libtinyxml.so，之前缺这个导致每 5s
# exited with status 1 循环重启。
PRODUCT_PACKAGES += \
    libtinyxml

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/gps/etc/flp.conf:system/etc/flp.conf \
    $(LOCAL_PATH)/gps/etc/gps.conf:system/etc/gps.conf \
    $(LOCAL_PATH)/gps/etc/izat.conf:system/etc/izat.conf \
    $(LOCAL_PATH)/gps/etc/lowi.conf:system/etc/lowi.conf \
    $(LOCAL_PATH)/gps/etc/sap.conf:system/etc/sap.conf \
    $(LOCAL_PATH)/gps/etc/xtwifi.conf:system/etc/xtwifi.conf

# IPv6
PRODUCT_PACKAGES += \
    ebtables \
    ethertypes

# IR
PRODUCT_PACKAGES += \
    remoteir.default

# IRQ
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/msm_irqbalance.conf:$(TARGET_COPY_OUT_VENDOR)/etc/msm_irqbalance.conf

# IRSC
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/sec_config:system/etc/sec_config

# Keylayouts
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/keylayout/synaptics_dsx.kl:system/usr/keylayout/synaptics_dsx.kl \
    $(LOCAL_PATH)/keylayout/gpio-keys.kl:system/usr/keylayout/gpio-keys.kl \
    $(LOCAL_PATH)/keylayout/qpnp_pon.kl:system/usr/keylayout/qpnp_pon.kl \
    $(LOCAL_PATH)/keylayout/tiny4412-key.kl:system/usr/keylayout/tiny4412-key.kl

# Lights
# 17.1 的 caf display（LA.UM.8.6）自带的 liblight 仍按 rgb_to_brightness() 换算，
# 20 级亮度到面板变成 137，37 级以上全饱和，所以继续用原厂 7.1 的预编译 HAL。
# 本地的 liblight/ 源码模块已移到 /root/g0335d_legacy/liblight：17.1 会给每个
# 可安装模块写安装规则，留着它就会和下面这条 PRODUCT_COPY_FILES 抢同一目标。
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/prebuilt/lights.msm8996.so:system/lib64/hw/lights.msm8996.so \
    $(LOCAL_PATH)/prebuilt/lights.msm8996.so:$(TARGET_COPY_OUT_VENDOR)/lib64/hw/lights.msm8996.so

# Media
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/media_codecs.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs.xml \
    $(LOCAL_PATH)/configs/media_codecs_performance.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_performance.xml \
    $(LOCAL_PATH)/configs/media_profiles.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_profiles.xml

PRODUCT_COPY_FILES += \
    frameworks/av/media/libstagefright/data/media_codecs_google_audio.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_google_audio.xml \
    frameworks/av/media/libstagefright/data/media_codecs_google_telephony.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_google_telephony.xml \
    frameworks/av/media/libstagefright/data/media_codecs_google_video.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_google_video.xml

# NFC
# The G0335D stock system has no NFC HAL or firmware; the hardware is not present.
# The NFC config here comes from the port baseline; its vendor source (nxp-nfc) is
# not consistent with this libnfc-nci version and cannot build, so it is disabled.
# PRODUCT_PACKAGES += \
#     com.android.nfc_extras \
#     com.nxp.nfc.nq \
#     nfc_nci.pn54x.default \
#     NQNfcNci \
#     nqnfcee_access.xml \
#     nqnfcse_access.xml \
#     Tag
#
# PRODUCT_COPY_FILES += \
#     $(LOCAL_PATH)/configs/nfc/libnfc-brcm.conf:system/etc/libnfc-brcm.conf \
#     $(LOCAL_PATH)/configs/nfc/libnfc-nxp.conf:system/etc/libnfc-nxp.conf

# OMX
PRODUCT_PACKAGES += \
    libc2dcolorconvert \
    libextmedia_jni \
    libOmxAacEnc \
    libOmxAmrEnc \
    libOmxCore \
    libOmxEvrcEnc \
    libOmxQcelp13Enc \
    libOmxVdec \
    libOmxVenc \
    libstagefrighthw

# Power
# 17.1 msm8996 uses the QTI power HAL (vendor/qcom/opensource/power) instead of
# the old per-device power.msm8996 module, which no longer exists.
PRODUCT_PACKAGES += \
    android.hardware.power@1.2-service-qti

# QMI
PRODUCT_PACKAGES += \
    libjson

# Ramdisk
PRODUCT_PACKAGES += \
    fstab.qcom \
    init.qcom.bt.sh \
    init.qcom.power.rc \
    init.qcom.rc \
    init.qcom.sh \
    init.qcom.usb.rc \
    init.qcom.usb.sh \
    ueventd.qcom.rc

# G0335D runtime helpers (system/etc, driven by services in init.qcom.rc)
PRODUCT_PACKAGES += \
    wifi_autoretry.sh \
    wlan_keep.sh \
    modem_hold.sh

# RIL
PRODUCT_PACKAGES += \
    librmnetctl \
    libxml2 \
    libprotobuf-cpp-full

# Sensors
# sensors.msm8996 was removed with the old qcom sensor HAL repo. 17.1 talks to
# the vendor sensors.ssc.so blob through the AOSP multihal (hals.conf below),
# whose impl/service packages are listed further down this file.

# Wifi
PRODUCT_PACKAGES += \
    ipacm \
    ipacm-diag \
    IPACM_cfg.xml \
    libqsap_sdk \
    libQWiFiSoftApCfg \
    libwpa_client \
    hostapd \
    dhcpcd.conf \
    wpa_supplicant \
    wpa_supplicant.conf \
    android.hardware.wifi@1.0-service \
    wificond

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/wifi/hostapd.accept:system/etc/hostapd/hostapd.accept \
    $(LOCAL_PATH)/wifi/hostapd.conf:system/etc/hostapd/hostapd_default.conf \
    $(LOCAL_PATH)/wifi/hostapd.deny:system/etc/hostapd/hostapd.deny \
    $(LOCAL_PATH)/wifi/p2p_supplicant_overlay.conf:system/etc/wifi/p2p_supplicant_overlay.conf \
    $(LOCAL_PATH)/wifi/wpa_supplicant_overlay.conf:system/etc/wifi/wpa_supplicant_overlay.conf

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/wifi/WCNSS_qcom_cfg.ini:system/etc/wifi/WCNSS_qcom_cfg.ini \
    $(LOCAL_PATH)/wifi/WCNSS_cfg.dat:system/etc/firmware/wlan/qca_cld/WCNSS_cfg.dat

# 17.1 dropped the 4096 hwui-memory variant and the xxxhdpi-4096 dalvik heap;
# xhdpi-4096 is the closest remaining match for a 4 GB / 1080p device.
$(call inherit-product, frameworks/native/build/phone-xhdpi-4096-dalvik-heap.mk)

# Gralloc：libgrallocutils 由 hardware/qcom-caf/msm8996/display/gralloc 的源码
# 模块提供（17.1 + GRALLOC1），不再从 vendor 拷 blob。

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/etc/manifest.xml:$(TARGET_COPY_OUT_VENDOR)/manifest.xml

# system-as-root 下 first-stage init 要在 ramdisk 里读 fstab（/fstab.qcom，
# ro.hardware=qcom）。root 侧那份仍然保留，给第二阶段的 fs_mgr 用。
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/etc/fstab.qcom:$(TARGET_COPY_OUT_RAMDISK)/fstab.qcom

# Composer service：17.1 起改回 AOSP 源码实现（与 op3/msm8996 一致）。
# AOSP 的 @2.1-service 是 HWC 的 HIDL 包装，运行期 dlopen
# /vendor/lib(64)/hw/hwcomposer.msm8996.so（qcom blob 保持不变）。
# 原来直接把 qcom 的 service+rc blob 覆盖进 /vendor，会让 soong 生成的安装
# 规则和 PRODUCT_COPY_FILES 抢同一个目标，kati 直接报 overriding commands。
PRODUCT_PACKAGES += \
    android.hardware.graphics.composer@2.1-impl \
    android.hardware.graphics.composer@2.1-service

# HWC workaround
PRODUCT_PROPERTY_OVERRIDES += \
    ro.hardware.hwcomposer=msm8996 \
    ro.hardware.lights=msm8996 \
    debug.sf.hw=1 \
    debug.egl.hw=1 \
    persist.sys.ui.hw=true

PRODUCT_COPY_FILES += \
    vendor/gree/g0335d/vendor/lib64/libmdmdetect.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libmdmdetect.so \
    vendor/gree/g0335d/vendor/lib/libmdmdetect.so:$(TARGET_COPY_OUT_VENDOR)/lib/libmdmdetect.so

# Force critical copies
# libsdmcore / libsdmutils 改由 display 源码（sdm/libs/{core,utils}）构建，
# 不再拷 blob；libsdm-disp-vndapis 在 8.6 源码里没有对应模块，仍用 blob。
PRODUCT_COPY_FILES += \
    vendor/gree/g0335d/vendor/lib64/libOpenCL.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libOpenCL.so \
    vendor/gree/g0335d/vendor/lib64/libsdm-disp-vndapis.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libsdm-disp-vndapis.so

# [stageL] SDM 扩展库：暂不启用（2026-12-13 12:43 实测失败）。
# 试过两份，结果完全相同：8.1 那份（aeced1a3）+ oneplus3 LOS 17.1 那份（5d700bfb，
# V@ 同代、core/utils 只差 8B/0B）都能加载（日志分别打出 Date: 03/12/18 与 11/13/19），
# 但 CompManager::Init 里 CreateResourceExtn 一律返回 kErrorNotSupported（Error = 2），
# composer 反复自杀、整屏黑。⇒ 与扩展库代际无关，问题在我们 core 交给 blob 的
# HWResourceInfo：blob 读 [x1,#143] 的 bool 去选 sdm.resource.blit / sdm.resource.default，
# 我们结构体 143 位置落的是另一个字段，于是它要的资源工厂根本没注册。
# 下一步要先把 HWResourceInfo 的字段偏移算出来（offsetof），或补丁那条 ldrb，再谈启用。
# PRODUCT_COPY_FILES += \
#     vendor/gree/g0335d/vendor/lib64/libsdmextension.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libsdmextension.so

# [stageK] mm-pp-dpps（service ppd）：7.1 二进制的 DT_NEEDED 里有 libandroid.so，最终拉进
# libandroid_runtime.so，在 [vendor] 命名空间下取不到 libprocessgroup 的 C 名 killProcessGroup
# （VNDK-SP 那份只导出 C++ 名），exec 阶段就 "CANNOT LINK"。可执行文件没有相机那种搭车位，
# 所以用 patchelf --add-needed 把 libshim_g0335d_processgroup.so 挂进 DT_NEEDED（列表首位）。
# 打补丁后的副本放在 prebuilt/bin 下，避免重跑 extract-files.sh 时被原始 blob 覆盖。
# 原始 blob 仍在 vendor/gree/g0335d/proprietary/vendor/bin/，md5 eef0b591...。
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/prebuilt/bin/mm-pp-dpps:$(TARGET_COPY_OUT_VENDOR)/bin/mm-pp-dpps

# [stageR] 传感器 get_process_name() 缺失的修法在 sensors HAL 的 service.rc 里
# （setenv LD_PRELOAD /vendor/lib64/libcutils_compat.so）。曾试过用 patchelf 把 shim
# 挂进 libizat_core.so 的 DT_NEEDED，patchelf 0.10 会把 PHDR 挪出第一个 PT_LOAD，
# bionic 直接拒绝加载（loaded phdr not in loadable segment），故放弃该路线。

# SF queryDisplayProperties workaround
PRODUCT_PROPERTY_OVERRIDES += \
    ro.surface_flinger.max_frame_buffer_acquired_buffers=3 \
    debug.sf.disable_backpressure=1

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/surfaceflinger_config.xml:$(TARGET_COPY_OUT_VENDOR)/etc/surfaceflinger_config.xml

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/bin/cnd_wrapper.sh:system/bin/cnd_wrapper.sh \
    $(LOCAL_PATH)/rootdir/bin/netmgrd_wrapper.sh:system/bin/netmgrd_wrapper.sh \
    $(LOCAL_PATH)/rootdir/bin/rild_wrapper.sh:system/bin/rild_wrapper.sh


# Default launcher: Trebuchet.
# Trebuchet 的 Android.mk 里有 LOCAL_OVERRIDES_PACKAGES := Home Launcher2 Launcher3，
# 系统内只留一个 HOME 候选，PackageManagerService.getDefaultHomeActivity() 会直接选它。
PRODUCT_PACKAGES += \
    Trebuchet

# WebView
PRODUCT_PACKAGES += \
    webview

# Device keys default (LineageSettings provider not ready at boot)
PRODUCT_PROPERTY_OVERRIDES += \
    ro.lineage.device.keys.default=0

# Disable device keys feature that reads LineageSettings at boot
PRODUCT_PROPERTY_OVERRIDES += \
    ro.lineage.device.keys.default=0

# LineageSettings provider (needed by PhoneWindowManager at boot)
PRODUCT_PACKAGES += \
    LineageSettingsProvider

# Panel node fallback (if cmdline panel is missing from DTB)
PRODUCT_PROPERTY_OVERRIDES += \
    ro.boot.panel.fallback=1

# Audio HAL
PRODUCT_PACKAGES += \
    android.hardware.audio@2.0-impl \
    android.hardware.audio.effect@2.0-impl \
    android.hardware.soundtrigger@2.0-impl

# Missing HALs
PRODUCT_PACKAGES += \
    android.hardware.graphics.composer@2.1-impl \
    android.hardware.health@1.0-impl \
    android.hardware.thermal@1.1-impl \
    android.hardware.configstore@1.0-impl

# Keymaster, gatekeeper, camera
# 17.1 起相机 provider 用 AOSP 源码（和 op3/msm8996 一样）：@2.4-impl 是 HIDL
# 包装层，运行期 hw_get_module 加载 camera.msm8996.so（qcom blob 不动）。
# 之前"用 8.0 blob 覆盖"的做法在 10 的构建里行不通：soong 给每个可安装模块都
# 写了安装规则，blob 拷贝到同一路径会被判定为重复命令。-impl 强制 32 位，
# 因为这台机器的相机 HAL 与 mm-qcamera-daemon 都是 32 位。
PRODUCT_PACKAGES += \
    android.hardware.keymaster@3.0-impl \
    android.hardware.gatekeeper@1.0-impl \
    android.hardware.camera.provider@2.4-impl:32 \
    android.hardware.camera.provider@2.4-service \
    android.hardware.camera.provider@2.4-external-service \
    libshim_camera \
    libshim_g0335d_camera \
    libshim_g0335d_processgroup \
    android.hardware.bluetooth@1.0 \
    android.hidl.base@1.0 \
    android.hidl.manager@1.0

# camera.msm8996.so (system/lib/hw, 32-bit) needs this at dlopen time
PRODUCT_COPY_FILES += \
    vendor/gree/g0335d/vendor/lib/libarcsoft_high_dynamic_range.so:system/lib/libarcsoft_high_dynamic_range.so

# ---------------------------------------------------------------------------
# 8.1 bring-up additions the upstream tree does not provide yet.
# Everything here is required for the hardware to work on this device; it is
# not a preference and it does not replace anything upstream already sets.
# ---------------------------------------------------------------------------

# HIDL service daemons. Upstream lists the -impl libraries only; 8.1 needs one
# service process per HAL, otherwise servicemanager has no provider to register
# and the framework logs "VINTF ... not found" before falling back to a stub.
PRODUCT_PACKAGES += \
    android.hardware.audio@2.0-service \
    android.hardware.keymaster@3.0-service \
    android.hardware.sensors@1.0-service \
    android.hardware.light@2.0-service \
    android.hardware.vibrator@1.0-service \
    android.hardware.health@1.0-service \
    android.hardware.gnss@1.0-service \
    android.hardware.gatekeeper@1.0-service \
    android.hardware.drm@1.0-service \
    android.hardware.drm@1.0-impl

# -impl libraries behind the services above.
PRODUCT_PACKAGES += \
    android.hardware.light@2.0-impl \
    android.hardware.sensors@1.0-impl \
    android.hardware.vibrator@1.0-impl

# sensors@1.0-impl (multihal) reads /vendor/etc/sensors/hals.conf; the 7.1 blob
# only carries the relative name "sensors.ssc.so" and multihal needs an
# absolute path, so the config has to be provided here.
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/sensors_hals.conf:$(TARGET_COPY_OUT_VENDOR)/etc/sensors/hals.conf

# 8.1 audio policy: audio_policy.conf is the 7.1 format and is ignored by the
# 8.1 audioserver, which only reads audio_policy_configuration.xml.
# 17.1 audio policy comes from the caf audio repo (qcom_target.mk points the
# qcom-audio pathmap at hardware/qcom-caf/$(QCOM_HARDWARE_VARIANT)/audio).
PRODUCT_COPY_FILES += \
    hardware/qcom-caf/msm8996/audio/configs/msm8996/audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_configuration.xml \
    hardware/qcom-caf/msm8996/audio/configs/msm8996/audio_effects.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_effects.xml \
    frameworks/av/services/audiopolicy/config/a2dp_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/a2dp_audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/usb_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/usb_audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/r_submix_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/r_submix_audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/audio_policy_volumes.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_volumes.xml \
    frameworks/av/services/audiopolicy/config/default_volume_tables.xml:$(TARGET_COPY_OUT_VENDOR)/etc/default_volume_tables.xml


# mm-qcamera-daemon is 32-bit and dlopens libOpenCL.so from /vendor/lib.
PRODUCT_COPY_FILES += \
    vendor/gree/g0335d/vendor/lib/libOpenCL.so:$(TARGET_COPY_OUT_VENDOR)/lib/libOpenCL.so

# Clean fixes (v47)
# LatinIME: use AOSP keyboard (no Google lib)
PRODUCT_PACKAGES += \
    LatinIME

# Disable QTI dataservices that crash on missing classes
PRODUCT_PROPERTY_OVERRIDES += \
    persist.vendor.qti.tether.disable=1 \
    persist.vendor.dpm.disable=1

# SAR 挂载点预置：SYSTEM_ROOT_IMAGE 下 `/` 是 ext4 ro，init 的 mkdir /persist
# 等必然失败（15.1 时代 rootfs 在 ramdisk 可写，所以没暴露）。缺目录会让
# mount_all 里这四项全部 (missing) -> fs_mgr_mount_all 返回 -1 ->
# queue_fs_event 失败 -> ro.crypto.state 不设 -> class_start main 永不触发
# -> zygote 不起、卡开机动画。
# 目标写 root/ 而非 system/：本树 system.img 是把 TARGET_ROOT_OUT 合并进
# system 后再打包，装到 system/ 的目录不会进镜像（实测）。
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/placeholder:root/persist/placeholder \
    $(LOCAL_PATH)/rootdir/placeholder:root/dsp/placeholder \
    $(LOCAL_PATH)/rootdir/placeholder:root/firmware/placeholder \
    $(LOCAL_PATH)/rootdir/placeholder:root/bt_firmware/placeholder

# 10 的 priv-app 权限白名单（缺项会让 system_server 抛 IllegalStateException）
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/privapp_whitelist_g0335d.xml:system/etc/permissions/privapp_whitelist_g0335d.xml
