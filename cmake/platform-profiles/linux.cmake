# SPDX-License-Identifier: MIT
# Linux x64, with GCC or Clang.

if (NOT CMAKE_CXX_COMPILER_ID MATCHES "GNU|Clang" OR NOT CMAKE_SYSTEM_PROCESSOR STREQUAL "x86_64" OR NOT CMAKE_SIZEOF_VOID_P EQUAL 8)
    message(FATAL_ERROR "The linux profile builds genonline_eos only for x86_64 with GCC or Clang, but this build is for "
        "${CMAKE_SYSTEM_PROCESSOR} with ${CMAKE_SIZEOF_VOID_P} byte pointers and the ${CMAKE_CXX_COMPILER_ID} compiler. Use the linux-x64 preset.")
endif()

genonline_platform_use(Platform Dlopen)

set(GENONLINE_EOS_COMPILE_OPTIONS -Wall -Wextra)

# The plugin library exports only GenOnlinePlugin_GetApi, as the Windows DLL does. It links static libraries.
set(CMAKE_CXX_VISIBILITY_PRESET hidden)
set(CMAKE_VISIBILITY_INLINES_HIDDEN ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

set(GENONLINE_EOS_SDK_RUNTIME_FILE Bin/libEOSSDK-Linux-Shipping.so)
set(GENONLINE_EOS_SDK_IMPORT_FILE "")

# The plugin library finds the EOS library in its own folder. The old tag makes the loader look there before
# LD_LIBRARY_PATH, which could name another EOS library.
set(GENONLINE_EOS_LIBRARY_RUN_PATH "$ORIGIN")

# A missing symbol fails the link instead of the load. libstdc++ and libgcc are linked in and kept private, so the plugin
# needs only glibc and the EOS library at run time.
set(GENONLINE_EOS_RELEASE_COMPILE_OPTIONS "")
set(GENONLINE_EOS_RELEASE_LINK_OPTIONS LINKER:--no-undefined LINKER:--disable-new-dtags LINKER:--exclude-libs,ALL
    -static-libstdc++ -static-libgcc)
