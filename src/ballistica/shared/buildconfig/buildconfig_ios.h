// Released under the MIT License. See LICENSE for details.

#ifndef BALLISTICA_SHARED_BUILDCONFIG_BUILDCONFIG_IOS_H_
#define BALLISTICA_SHARED_BUILDCONFIG_BUILDCONFIG_IOS_H_

#define BA_ARCH "arm64"
#define BA_PLATFORM "ios"
#define BA_VARIANT "generic"
#define BA_VARIANT_GENERIC 1
#define BA_PLATFORM_IOS 1
#define BA_PLATFORM_IOS_TVOS 1
#define BA_XCODE_BUILD 1
#define BA_MONOLITHIC_BUILD 1
#define BA_DEFINE_MAIN 0
#define BA_CONTAINS_PYTHON_DIST 1
#define BA_ENABLE_AUDIO 0
#define BA_ENABLE_OPENGL 1
#define BA_OPENGL_IS_ES 1
#define BA_USE_ANGLE 0
#define BA_SDL_BUILD 0
#define BA_MINSDL_BUILD 1
#define BA_ENABLE_SDL_JOYSTICKS 0
#define BA_ENABLE_OS_FONT_RENDERING 0
#define BA_USE_STORE_KIT 0
#define BA_USE_GAME_CENTER 0
#define dTRIMESH_ENABLED 1
#define dNODEBUG 1
#define GL_SILENCE_DEPRECATION 1

#if !BA_DEBUG_BUILD
#ifndef NDEBUG
#define NDEBUG
#endif
#endif

#include "ballistica/shared/buildconfig/buildconfig_common.h"

#endif  // BALLISTICA_SHARED_BUILDCONFIG_BUILDCONFIG_IOS_H_
