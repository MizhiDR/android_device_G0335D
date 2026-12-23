LOCAL_PATH := $(call my-dir)

# 64-bit copy of the VNDK compatibility shim, for /vendor/bin/mm-pp-dpps.
#
# mm-pp-dpps is an executable, so there is no "free ride" like the camera HAL has
# with libshim_g0335d_camera sitting in its DT_NEEDED list: patchelf has to add the
# dependency to the blob itself. The source is shared with the camera shim on
# purpose -- it is the same set of missing plain-C symbols, just built for the
# other ABI.
include $(CLEAR_VARS)
LOCAL_MODULE := libshim_g0335d_processgroup
LOCAL_SRC_FILES := ../camera_shim/compat_shim.cpp
LOCAL_SHARED_LIBRARIES := liblog libdl
LOCAL_MULTILIB := 64
LOCAL_MODULE_TAGS := optional
LOCAL_VENDOR_MODULE := true
include $(BUILD_SHARED_LIBRARY)
