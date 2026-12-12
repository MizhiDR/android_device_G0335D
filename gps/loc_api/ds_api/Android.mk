ifneq ($(BUILD_TINY_ANDROID),true)

LOCAL_PATH := $(call my-dir)

include $(CLEAR_VARS)

LOCAL_MODULE := libloc_ds_api

LOCAL_MODULE_TAGS := optional

LOCAL_SHARED_LIBRARIES := \
    libutils \
    libcutils \
    libqmi_cci \
    libqmi_common_so \
    libgps.utils \
    libdsi_netctrl \
    libqmiservices \
    libloc_pla

LOCAL_SRC_FILES += \
    ds_client.c

LOCAL_CFLAGS += \
    -fno-short-enums \
    -D_ANDROID_

LOCAL_COPY_HEADERS_TO:= libloc_ds_api/

LOCAL_COPY_HEADERS:= \
    ds_client.h

LOCAL_LDFLAGS += -Wl,--export-dynamic

## Includes
LOCAL_C_INCLUDES := \
    $(TARGET_OUT_HEADERS)/libloc_eng \
    $(TARGET_OUT_HEADERS)/qmi-framework/inc \
    $(TARGET_OUT_HEADERS)/qmi/inc \
    $(TARGET_OUT_HEADERS)/gps.utils \
    $(TARGET_OUT_HEADERS)/data/inc \
    $(TARGET_OUT_HEADERS)/libloc_pla


LOCAL_PRELINK_MODULE := false

# [stageC] copy_headers.mk requires LOCAL_USE_VNDK when BOARD_VNDK_VERSION is set
ifdef BOARD_VNDK_VERSION
LOCAL_USE_VNDK := true
# [stageC] hardware/gps.h
LOCAL_C_INCLUDES += hardware/libhardware/include
# [stageC] 统一强制包含兼容头
LOCAL_CFLAGS += -include device/gree/g0335d/gps/gps_vndk_compat.h
endif
include $(BUILD_SHARED_LIBRARY)

endif # not BUILD_TINY_ANDROID
