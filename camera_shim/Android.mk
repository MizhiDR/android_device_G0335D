LOCAL_PATH := $(call my-dir)

# Kept for the old 7.1 HAL layout: nobody links against this one any more, but
# it costs nothing and keeps the symbol available if a framework-side blob needs
# it again.
include $(CLEAR_VARS)
LOCAL_MODULE := libshim_camera
LOCAL_SRC_FILES := camera_shim.cpp
LOCAL_SHARED_LIBRARIES := libgui libbinder libutils
LOCAL_MULTILIB := 32
LOCAL_MODULE_TAGS := optional
include $(BUILD_SHARED_LIBRARY)

# This is the copy the 8.0 camera HAL actually loads: camera.msm8996.so lists it
# in DT_NEEDED. It replaces the vendor prebuilt of the same name, because that
# one only carries the DisplayEventReceiver stub and cannot publish qservice.
# The arcsoft dual-cam library is linked in on purpose: the prebuilt shim did
# the same, which keeps it mapped before the HAL probes dual camera support.
include $(CLEAR_VARS)
LOCAL_MODULE := libshim_g0335d_camera
LOCAL_SRC_FILES := camera_shim.cpp compat_shim.cpp
# [stageC] VNDK 下 vendor 模块不能链 vndk_private 的 libgui；本 shim 一个 gui 符号
# 都不用（只用到 libbinder 的 IServiceManager 与 libutils 的 String16），故移除。
# [stageK] compat_shim.cpp 提供 libandroid_runtime 在 [vendor] 命名空间下取不到的 C 符号
# （libprocessgroup 的 5 个 + libcutils 的 4 个 qtaguid_*），转发到 VNDK-SP 的 C++ 实现。
LOCAL_SHARED_LIBRARIES := libbinder libutils liblog libdl
LOCAL_MULTILIB := 32
LOCAL_MODULE_TAGS := optional
LOCAL_VENDOR_MODULE := true
LOCAL_LDLIBS := -Wl,--no-as-needed \
    $(LOCAL_PATH)/../../../../vendor/gree/g0335d/vendor/lib/libarcsoft_dualcam_refocus.so \
    -Wl,--as-needed
include $(BUILD_SHARED_LIBRARY)
