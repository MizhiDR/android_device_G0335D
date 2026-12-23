/*
 * GREE G0335D VNDK compatibility shim: plain-C entry points.
 *
 * Why this file exists
 * --------------------
 * Several 7.1-era vendor blobs pull libandroid_runtime.so into a vendor process:
 *
 *   camera.msm8996.so -> libarcsoft_nighthawk.so -> libandroid.so -> libandroid_runtime.so
 *   /vendor/bin/mm-pp-dpps  (DT_NEEDED libandroid_runtime.so)
 *   fingerprint.qcom.so, the IMS libraries, liblocationservice_glue.so, ...
 *
 * libandroid_runtime imports a set of plain-C functions from libprocessgroup.so
 * and libcutils.so. Under the [vendor] namespace the linker searches
 * /system/${LIB}/vndk-sp-29 *before* /system/${LIB}, and the VNDK-SP builds of
 * those two libraries only carry the C++ mangled forms (libprocessgroup) or omit
 * the legacy socket-tagging helpers entirely (libcutils). The C names therefore
 * never resolve and the process dies with
 *
 *   cannot locate symbol "killProcessGroup" referenced by libandroid_runtime.so
 *
 * which hw_get_module then reports as a meaningless "-22 Invalid argument".
 *
 * Nothing is reimplemented here: every entry point forwards to the implementation
 * that the VNDK-SP library does export, so behaviour is identical to the platform
 * library. Both 32-bit and 64-bit builds of this file are valid.
 */

#include <dlfcn.h>
#include <errno.h>
#include <fcntl.h>
#include <stdint.h>
#include <sys/types.h>
#include <unistd.h>

#include <log/log.h>

namespace {

// ---------------------------------------------------------------- libprocessgroup

void *processgroup_handle() {
    // Resolves through the [vendor] namespace to the VNDK-SP copy, which is the
    // one that actually carries the mangled entry points.
    static void *handle = dlopen("libprocessgroup.so", RTLD_NOW);
    return handle;
}

template <typename Fn>
Fn processgroup_symbol(const char *mangled) {
    void *handle = processgroup_handle();
    if (handle == nullptr) {
        ALOGE("vndk_shim: libprocessgroup.so unavailable: %s", dlerror());
        return nullptr;
    }
    Fn fn = reinterpret_cast<Fn>(dlsym(handle, mangled));
    if (fn == nullptr) {
        ALOGE("vndk_shim: %s missing: %s", mangled, dlerror());
    }
    return fn;
}

// ---------------------------------------------------------------- libcutils

// Same shape as system/core/libcutils/qtaguid.cpp: the real work lives in
// libnetd_client.so, and every failure degrades to -EREMOTEIO so that callers
// simply see "tagging not supported" instead of crashing.
struct NetdClient {
    int (*tag_socket)(int, uint32_t, uid_t);
    int (*untag_socket)(int);
    int (*set_counter_set)(uint32_t, uid_t);
    int (*delete_tag_data)(uint32_t, uid_t);
};

int tag_socket_unavailable(int, uint32_t, uid_t) {
    return -EREMOTEIO;
}

int untag_socket_unavailable(int) {
    return -EREMOTEIO;
}

int set_counter_set_unavailable(uint32_t, uid_t) {
    return -EREMOTEIO;
}

int delete_tag_data_unavailable(uint32_t, uid_t) {
    return -EREMOTEIO;
}

NetdClient load_netd_client() {
    NetdClient client = {tag_socket_unavailable, untag_socket_unavailable,
                         set_counter_set_unavailable, delete_tag_data_unavailable};

    void *handle = dlopen("libnetd_client.so", RTLD_NOW);
    if (handle == nullptr) {
        ALOGW("vndk_shim: libnetd_client.so unavailable: %s", dlerror());
        return client;
    }

    auto tag = reinterpret_cast<int (*)(int, uint32_t, uid_t)>(dlsym(handle, "tagSocket"));
    auto untag = reinterpret_cast<int (*)(int)>(dlsym(handle, "untagSocket"));
    auto counter = reinterpret_cast<int (*)(uint32_t, uid_t)>(dlsym(handle, "setCounterSet"));
    auto erase = reinterpret_cast<int (*)(uint32_t, uid_t)>(dlsym(handle, "deleteTagData"));

    if (tag != nullptr) {
        client.tag_socket = tag;
    }
    if (untag != nullptr) {
        client.untag_socket = untag;
    }
    if (counter != nullptr) {
        client.set_counter_set = counter;
    }
    if (erase != nullptr) {
        client.delete_tag_data = erase;
    }
    return client;
}

const NetdClient &netd_client() {
    static NetdClient instance = load_netd_client();
    return instance;
}

}  // namespace

// ---------------------------------------------------------------- libprocessgroup

extern "C" int killProcessGroup(uid_t uid, int initialPid, int signal) {
    typedef int (*Fn)(uid_t, int, int);
    static Fn fn = processgroup_symbol<Fn>("_Z16killProcessGroupjii");
    return fn != nullptr ? fn(uid, initialPid, signal) : -1;
}

extern "C" int createProcessGroup(uid_t uid, int initialPid, bool memControl) {
    typedef int (*Fn)(uid_t, int, bool);
    static Fn fn = processgroup_symbol<Fn>("_Z18createProcessGroupjib");
    return fn != nullptr ? fn(uid, initialPid, memControl) : -1;
}

extern "C" int removeAllProcessGroups() {
    typedef int (*Fn)();
    static Fn fn = processgroup_symbol<Fn>("_Z22removeAllProcessGroupsv");
    return fn != nullptr ? fn() : -1;
}

extern "C" bool UsePerAppMemcg() {
    typedef bool (*Fn)();
    static Fn fn = processgroup_symbol<Fn>("_Z14UsePerAppMemcgv");
    return fn != nullptr ? fn() : false;
}

extern "C" void DropTaskProfilesResourceCaching() {
    typedef void (*Fn)();
    static Fn fn = processgroup_symbol<Fn>("_Z31DropTaskProfilesResourceCachingv");
    if (fn != nullptr) {
        fn();
    }
}

// ---------------------------------------------------------------- libcutils

extern "C" int qtaguid_tagSocket(int sockfd, int tag, uid_t uid) {
    // Refuse to hand a stale fd to netd: it could reopen the same fd number and
    // tag an unrelated socket. Same check as the platform implementation.
    int res = fcntl(sockfd, F_GETFD);
    if (res < 0) {
        return res;
    }
    return netd_client().tag_socket(sockfd, static_cast<uint32_t>(tag), uid);
}

extern "C" int qtaguid_untagSocket(int sockfd) {
    int res = fcntl(sockfd, F_GETFD);
    if (res < 0) {
        return res;
    }
    return netd_client().untag_socket(sockfd);
}

extern "C" int qtaguid_setCounterSet(int counterSetNum, uid_t uid) {
    return netd_client().set_counter_set(static_cast<uint32_t>(counterSetNum), uid);
}

extern "C" int qtaguid_deleteTagData(int tag, uid_t uid) {
    return netd_client().delete_tag_data(static_cast<uint32_t>(tag), uid);
}

// ---------------------------------------------------------------- libcutils (legacy C API)

// get_process_name()/set_process_name() lived in libcutils up to Android 9 and were
// dropped in Android 10. libizat_core.so (QTI location/izat core, needed by
// liblocationservice.so -> sensors.ssc.so) still calls it, so the sensors HAL cannot
// dlopen its sub-HAL:
//
//   dlopen failed: cannot locate symbol "get_process_name"
//   referenced by "/vendor/lib64/libizat_core.so"
//
// The 8.1 implementation simply returns the cached name, which starts as "unknown"
// and only changes if somebody calls set_process_name(). Reproduce that behaviour
// (the name is only used for log lines), but read /proc/self/cmdline as a fallback so
// the value is at least meaningful when the cache was never set.
extern "C" int get_process_name(char *buf, int len) {
    if (buf == nullptr || len <= 0) {
        return -1;
    }

    int fd = open("/proc/self/cmdline", O_RDONLY | O_CLOEXEC);
    if (fd >= 0) {
        ssize_t n = read(fd, buf, static_cast<size_t>(len - 1));
        close(fd);
        if (n > 0) {
            buf[n] = '\0';
            // cmdline is NUL separated; keep the first token only.
            for (ssize_t i = 0; i < n; ++i) {
                if (buf[i] == '\0') {
                    break;
                }
                if (buf[i] == ' ') {
                    buf[i] = '_';
                }
            }
            return 0;
        }
    }

    if (len < 8) {
        return -1;
    }
    const char unknown[] = "unknown";
    for (int i = 0; i < 8; ++i) {
        buf[i] = unknown[i];
    }
    buf[7] = '\0';
    return 0;
}

extern "C" void set_process_name(const char *) {
    // Nothing caches per-process name in this shim; callers only use it for logs.
}
