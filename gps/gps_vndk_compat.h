/*
 * [stageC] Project Treble 阶段 C 兼容头。
 *
 * 背景：device/gree/g0335d/gps 是从 8.1 vendor 树搬来的定位源码，开启
 * LOCAL_USE_VNDK 后编译走 VNDK 版头文件（-nostdlibinc + include_vndk），
 * 原先"由 libcutils/liblog 私有头顺带带入"的标准头不再出现，导致
 * sleep()/close()/snprintf()/struct timeval/F_OK 等报未声明。
 *
 * 与其逐个源文件补 include，这里统一强制包含（见各 Android.mk 的
 * LOCAL_CFLAGS += -include ...）。只加标准 C/POSIX 头，不引入任何
 * Android 私有接口，因此不会破坏 VNDK 约束。
 */
#ifndef G0335D_GPS_VNDK_COMPAT_H
#define G0335D_GPS_VNDK_COMPAT_H

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <fcntl.h>
#include <errno.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <sys/time.h>

#endif  /* G0335D_GPS_VNDK_COMPAT_H */
