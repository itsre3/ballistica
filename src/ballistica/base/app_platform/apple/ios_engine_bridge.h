// Released under the MIT License. See LICENSE for details.

#ifndef BALLISTICA_BASE_APP_PLATFORM_APPLE_IOS_ENGINE_BRIDGE_H_
#define BALLISTICA_BASE_APP_PLATFORM_APPLE_IOS_ENGINE_BRIDGE_H_

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

int BallisticaIOSStartEngine(void);
int BallisticaIOSTryRender(void);
void BallisticaIOSSetScreenResolution(int width, int height);
void BallisticaIOSSetAppActive(int active);
void BallisticaIOSSuspendApp(void);
void BallisticaIOSUnsuspendApp(void);
void BallisticaIOSPushTouchEvent(int type, uintptr_t touch, int overall,
                                 float x, float y);

#ifdef __cplusplus
}
#endif

#endif  // BALLISTICA_BASE_APP_PLATFORM_APPLE_IOS_ENGINE_BRIDGE_H_
