# SPDX-License-Identifier: MIT
# macOS, 64-bit, with Clang.

if (NOT CMAKE_CXX_COMPILER_ID MATCHES "Clang" OR NOT CMAKE_SIZEOF_VOID_P EQUAL 8)
    message(FATAL_ERROR "The macos profile builds genonline_eos only for 64-bit with Clang, but this build has "
        "${CMAKE_SIZEOF_VOID_P} byte pointers and the ${CMAKE_CXX_COMPILER_ID} compiler. Use the macos-arm64 preset.")
endif()

genonline_platform_use(Platform Dlopen)

set(GENONLINE_EOS_COMPILE_OPTIONS -Wall -Wextra)

# The plugin library exports only GenOnlinePlugin_GetApi, as the Windows DLL does.
set(CMAKE_CXX_VISIBILITY_PRESET hidden)
set(CMAKE_VISIBILITY_INLINES_HIDDEN ON)

set(GENONLINE_EOS_SDK_RUNTIME_FILE Bin/libEOSSDK-Mac-Shipping.dylib)
set(GENONLINE_EOS_SDK_IMPORT_FILE "")

# The plugin library finds the EOS library in its own folder.
set(GENONLINE_EOS_LIBRARY_RUN_PATH "@loader_path")

set(GENONLINE_EOS_RELEASE_COMPILE_OPTIONS "")
set(GENONLINE_EOS_RELEASE_LINK_OPTIONS "")
