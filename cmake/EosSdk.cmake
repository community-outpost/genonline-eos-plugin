# SPDX-License-Identifier: MIT
# Imports the EOS SDK library that the platform profile names as the target Eos::Sdk.

set(GENONLINE_EOS_SDK_RUNTIME "${GENONLINE_EOS_SDK_DIR}/${GENONLINE_EOS_SDK_RUNTIME_FILE}")
set(GENONLINE_EOS_SDK_REQUIRED "${GENONLINE_EOS_SDK_DIR}/Include/eos_sdk.h" "${GENONLINE_EOS_SDK_RUNTIME}")
if (GENONLINE_EOS_SDK_IMPORT_FILE)
    set(GENONLINE_EOS_SDK_IMPLIB "${GENONLINE_EOS_SDK_DIR}/${GENONLINE_EOS_SDK_IMPORT_FILE}")
    list(APPEND GENONLINE_EOS_SDK_REQUIRED "${GENONLINE_EOS_SDK_IMPLIB}")
endif()

foreach(required IN LISTS GENONLINE_EOS_SDK_REQUIRED)
    if (NOT EXISTS "${required}")
        message(FATAL_ERROR "The EOS SDK is incomplete for the ${GENONLINE_PLATFORM} profile: ${required} is missing. Set GENONLINE_EOS_SDK_DIR to a folder with Include, Lib and Bin.")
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
