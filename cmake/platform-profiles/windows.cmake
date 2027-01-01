# SPDX-License-Identifier: MIT
# Windows x86, the platform the game ships on, and Windows x64, with MSVC or clang-cl.

if (NOT MSVC OR NOT MSVC_CXX_ARCHITECTURE_ID MATCHES "^(X86|x64)$")
    message(FATAL_ERROR "The windows profile builds genonline_eos only for x86 or x64 with MSVC or clang-cl, but this is "
        "${CMAKE_SYSTEM_NAME} with ${CMAKE_SIZEOF_VOID_P} byte pointers and the ${CMAKE_CXX_COMPILER_ID} compiler. Use a "
        "win32 or win64 preset, or the x86 or x64 Visual Studio environment.")
endif()

genonline_platform_use(Platform Win32)

# The plugin links the CRT statically so the game needs no extra runtime for it.
set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>")

set(GENONLINE_EOS_COMPILE_OPTIONS /W4 /permissive- /utf-8)

if (CMAKE_SIZEOF_VOID_P EQUAL 8)
    set(eosPlatform Win64)
else()
    set(eosPlatform Win32)
endif()
set(GENONLINE_EOS_SDK_RUNTIME_FILE Bin/EOSSDK-${eosPlatform}-Shipping.dll)
set(GENONLINE_EOS_SDK_IMPORT_FILE Lib/EOSSDK-${eosPlatform}-Shipping.lib)

# The Win32 adapter loads the EOS library from the folder of the plugin library through the altered search path.
set(GENONLINE_EOS_LIBRARY_RUN_PATH "")

# Release builds keep a PDB outside the staged folder for crash reports.
set(GENONLINE_EOS_RELEASE_COMPILE_OPTIONS /Zi)
set(GENONLINE_EOS_RELEASE_LINK_OPTIONS /DEBUG /OPT:REF /OPT:ICF)
