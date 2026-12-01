/*
 * camera.msm8996.so (Android 7.1 blob) calls the old no-argument
 * android::DisplayEventReceiver::DisplayEventReceiver(). Android 8.1 only
 * has DisplayEventReceiver(ISurfaceComposer::VsyncSource), so forward the
 * old symbol to it with eVsyncSourceApp (= 0), the 8.1 default argument.
 */
#include <dlfcn.h>
#include <binder/IServiceManager.h>
#include <utils/String16.h>

extern "C" void _ZN7android20DisplayEventReceiverC1ENS_16ISurfaceComposer11VsyncSourceE(void *self, int vsyncSource);

extern "C" void _ZN7android20DisplayEventReceiverC1Ev(void *self) {
    _ZN7android20DisplayEventReceiverC1ENS_16ISurfaceComposer11VsyncSourceE(self, 0);
}

/*
 * Android 8.0 split binder into three domains: /dev/binder (framework),
 * /dev/vndbinder (vendor) and /dev/hwbinder (HIDL). The HWC runs in a vendor
 * process and publishes "display.qservice" on vndservicemanager, while
 * mediaserver - which hosts the 7.1 camera HAL - is a framework process bound
 * to /dev/binder. The HAL can therefore never see that service, and
 * IServiceManager::getService() blocks for 5 x 1s before returning null. That
 * 4s stall inside open() is what widens the open/destroy race and crashes
 * CAM_defrdWrk with a null pointer.
 *
 * Register a local instance on the framework servicemanager so the HAL binds
 * immediately. The object is the real QService from libqservice.so, which is
 * already mapped into this process as a dependency of the camera HAL, so the
 * HAL's IQClient callbacks behave exactly as they did on 7.1.
 */
static void gree_register_qservice() {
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

__attribute__((constructor)) static void gree_camera_shim_init() {
    gree_register_qservice();
}
