// Released under the MIT License. See LICENSE for details.

#if BA_PLATFORM_IOS

#include "ballistica/base/app_platform/apple/ios_engine_bridge.h"

#include "ballistica/base/app_adapter/app_adapter_apple.h"
#include "ballistica/base/base.h"
#include "ballistica/base/graphics/graphics.h"
#include "ballistica/base/input/input.h"
#include "ballistica/base/logic/logic.h"
#include "ballistica/base/app_platform/apple/from_swift.h"
#include "ballistica/core/platform/platform.h"
#include "ballistica/core/support/core_config.h"
#include "ballistica/shared/ballistica.h"
#include "ballistica/shared/foundation/event_loop.h"

namespace {

bool g_engine_start_attempted{};

}  // namespace

int BallisticaIOSStartEngine(void) {
  if (g_engine_start_attempted) {
    return 0;
  }
  g_engine_start_attempted = true;

  BallisticaKit::UIKitFromCpp::cacheDeviceIdentity();
  char app_name[] = "BallisticaKit";
  char* argv[] = {app_name, nullptr};
  auto config = ballistica::core::CoreConfig::ForArgsAndEnvVars(
      1, argv, ballistica::core::Platform::TimeSinceEpochSeconds());
  return ballistica::MonolithicMain(config);
}

int BallisticaIOSTryRender(void) {
  if (ballistica::base::g_base == nullptr) {
    return 0;
  }
  return ballistica::base::AppAdapterApple::Get(ballistica::base::g_base)
                 ->TryRender()
             ? 1
             : 0;
}

void BallisticaIOSSetScreenResolution(int width, int height) {
  if (ballistica::base::g_base == nullptr
      || ballistica::base::g_base->logic == nullptr) {
    return;
  }
  ballistica::base::g_base->logic->event_loop()->PushCall([width, height] {
    ballistica::base::g_base->graphics->SetScreenResolution(
        static_cast<float>(width), static_cast<float>(height));
  });
}

void BallisticaIOSSetAppActive(int active) {
  if (ballistica::base::g_base != nullptr) {
    ballistica::base::g_base->SetAppActive(active != 0);
  }
}

void BallisticaIOSSuspendApp(void) {
  if (ballistica::base::g_base != nullptr) {
    ballistica::base::g_base->SuspendApp();
  }
}

void BallisticaIOSUnsuspendApp(void) {
  if (ballistica::base::g_base != nullptr) {
    ballistica::base::g_base->UnsuspendApp();
  }
}

void BallisticaIOSPushTouchEvent(int type, uintptr_t touch, int overall,
                                 float x, float y) {
  if (ballistica::base::g_base == nullptr || type < 0 || type > 3) {
    return;
  }
  ballistica::base::TouchEvent event;
  event.type = static_cast<ballistica::base::TouchEvent::Type>(type);
  event.touch = reinterpret_cast<void*>(touch);
  event.overall = overall != 0;
  event.x = x;
  event.y = y;
  ballistica::base::g_base->input->PushTouchEvent(event);
}

#endif  // BA_PLATFORM_IOS
