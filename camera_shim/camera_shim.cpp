/*
 * GREE G0335D camera shim.
 *
 * camera.msm8996.so (8.0 blob) has "libshim_g0335d_camera.so" in DT_NEEDED, so
 * this library is loaded by the camera provider process and its constructor is
 * the only reliable place to run code before the HAL is initialised.
 *
 * Job 1: provide the old DisplayEventReceiver symbol.
 *   The HAL calls android::DisplayEventReceiver::DisplayEventReceiver() with no
 *   arguments. Android 8.1 only exports the variant that takes
 *   ISurfaceComposer::VsyncSource, and only as the C2 base-object constructor,
 *   so the no-argument symbol would stay undefined and the HAL would never
 *   load. The object itself is two 4-byte members (sp<IDisplayEventConnection>
 *   plus a unique_ptr<gui::BitTube>), so zeroing those 8 bytes makes the HAL
 *   treat the event connection as absent -- which is exactly what the vendor's
 *   prebuilt shim did: its entire .text was
 *       mov r1, #0 ; strb r1, [r0, #0..7] ; bx lr
 *   Do not call into libgui here: 8.1 has no C1(VsyncSource) to forward to, and
 *   the C2 variant would try to reach SurfaceFlinger during HAL load.
 *
 * Job 2: publish display.qservice on the framework binder.
 *   Android 8.0 split binder into /dev/binder (framework), /dev/vndbinder
 *   (vendor) and /dev/hwbinder (HIDL). The HWC publishes "display.qservice" on
 *   vndservicemanager, but the camera HAL resolves it through the framework
 *   servicemanager, so getService() blocks for 5 x 1s before returning null.
 *   That stall inside open() widens the open/destroy race and crashes
 *   CAM_defrdWrk on a null pointer.
 *
 *   Register a local instance on the framework servicemanager instead. The
 *   object is the real QService from libqservice.so, which is already mapped
 *   into this process as a dependency of the camera HAL, so the HAL's IQClient
 *   callbacks behave as they did on 7.1.
 */
#include <dlfcn.h>
#include <fcntl.h>
#include <unistd.h>

#include <binder/IServiceManager.h>
#include <utils/String16.h>

namespace {

const int kDisplayEventReceiverSize = 8;  // sp<IDisplayEventConnection> + unique_ptr<BitTube>

void zero_display_event_receiver(void *self) {
    if (self == NULL) {
        return;
    }
    volatile unsigned int *words = static_cast<volatile unsigned int *>(self);
    for (int i = 0; i < kDisplayEventReceiverSize / 4; ++i) {
        words[i] = 0;
    }
}

// The provider runs in the hal_camera_default domain, which is only granted
// hwbinder_use - no /dev/binder and no /dev/vndbinder. Calling
// defaultServiceManager() there would make ProcessState try to open
// /dev/binder, fail, and leave a permanently broken instance behind, so probe
// the device node first and stay away entirely when it is not reachable.
bool framework_binder_reachable() {
    int fd = open("/dev/binder", O_RDWR | O_CLOEXEC);
    if (fd < 0) {
        return false;
    }
    close(fd);
    return true;
}

void register_qservice() {
    if (!framework_binder_reachable()) {
        return;  // SELinux does not let this domain talk to the framework binder
    }

    android::sp<android::IServiceManager> sm = android::defaultServiceManager();
    if (sm == NULL) {
        return;
    }
    if (sm->checkService(android::String16("display.qservice")) != NULL) {
        return;  // already published by someone else
    }

    void *handle = dlopen("libqservice.so", RTLD_NOW);
    if (handle == NULL) {
        handle = dlopen("/system/vendor/lib/libqservice.so", RTLD_NOW);
    }
    if (handle == NULL) {
        return;
    }

    typedef void (*qservice_init_t)();
    qservice_init_t init_fn =
            reinterpret_cast<qservice_init_t>(dlsym(handle, "_ZN8qService8QService4initEv"));
    if (init_fn != NULL) {
        init_fn();
    }
}

}  // namespace

extern "C" void _ZN7android20DisplayEventReceiverC1Ev(void *self) {
    zero_display_event_receiver(self);
}

extern "C" void _ZN7android20DisplayEventReceiverC2Ev(void *self) {
    zero_display_event_receiver(self);
}

__attribute__((constructor)) static void gree_camera_shim_init() {
    register_qservice();
}
