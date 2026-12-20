#pragma once

#include <KConfig>
#include <QtGlobal>
#include <kconfig_version.h>

inline bool syncKConfig(KConfig &config) {
#if KCONFIG_VERSION >= QT_VERSION_CHECK(6, 33, 0)
    return config.syncNow();
#else
    return config.sync();
#endif
}
