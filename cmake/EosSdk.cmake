# SPDX-License-Identifier: MIT
# Imports the Windows x86, Windows x64 or Linux x64 EOS SDK library as the target Eos::Sdk.

if (GENONLINE_EOS_LINUX)
    set(eosTarget "Linux x64")
    set(GENONLINE_EOS_SDK_RUNTIME "${GENONLINE_EOS_SDK_DIR}/Bin/libEOSSDK-Linux-Shipping.so")
    set(GENONLINE_EOS_SDK_IMPLIB "")
else()
    if (CMAKE_SIZEOF_VOID_P EQUAL 8)
        set(eosPlatform Win64)
        set(eosTarget "Windows x64")
    else()
        set(eosPlatform Win32)
        set(eosTarget "Windows x86")
    endif()
    set(GENONLINE_EOS_SDK_RUNTIME "${GENONLINE_EOS_SDK_DIR}/Bin/EOSSDK-${eosPlatform}-Shipping.dll")
    set(GENONLINE_EOS_SDK_IMPLIB "${GENONLINE_EOS_SDK_DIR}/Lib/EOSSDK-${eosPlatform}-Shipping.lib")
endif()

foreach(required "${GENONLINE_EOS_SDK_DIR}/Include/eos_sdk.h" "${GENONLINE_EOS_SDK_RUNTIME}" ${GENONLINE_EOS_SDK_IMPLIB})
    if (NOT EXISTS "${required}")
        message(FATAL_ERROR "The EOS SDK is incomplete for ${eosTarget}: ${required} is missing. Set GENONLINE_EOS_SDK_DIR to a folder with Include, Lib and Bin.")
    endif()
endforeach()

add_library(eos_sdk SHARED IMPORTED GLOBAL)
set_target_properties(eos_sdk PROPERTIES
    IMPORTED_LOCATION "${GENONLINE_EOS_SDK_RUNTIME}"
    INTERFACE_INCLUDE_DIRECTORIES "${GENONLINE_EOS_SDK_DIR}/Include")
if (GENONLINE_EOS_SDK_IMPLIB)
    set_target_properties(eos_sdk PROPERTIES IMPORTED_IMPLIB "${GENONLINE_EOS_SDK_IMPLIB}")
endif()
add_library(Eos::Sdk ALIAS eos_sdk)
