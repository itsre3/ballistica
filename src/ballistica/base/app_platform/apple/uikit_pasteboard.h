// Released under the MIT License. See LICENSE for details.

#ifndef BALLISTICA_BASE_APP_PLATFORM_APPLE_UIKIT_PASTEBOARD_H_
#define BALLISTICA_BASE_APP_PLATFORM_APPLE_UIKIT_PASTEBOARD_H_

#if BA_PLATFORM_IOS

#include <functional>
#include <optional>
#include <string>

auto UIKitPasteboardHasText() -> bool;
void UIKitPasteboardSetText(const std::string& text);
void UIKitPasteboardGetTextAsync(
    std::function<void(std::optional<std::string>)> completion);

#endif  // BA_PLATFORM_IOS

#endif  // BALLISTICA_BASE_APP_PLATFORM_APPLE_UIKIT_PASTEBOARD_H_
