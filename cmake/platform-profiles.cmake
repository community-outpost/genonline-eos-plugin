# SPDX-License-Identifier: MIT
# Platform profiles. A profile in cmake/platform-profiles holds everything that depends on one platform: the compiler it
# needs, the compile options, the files of the EOS SDK, the plugin library settings and the adapter of each port.
# A port that the profile does not name uses its Null adapter.

set(GENONLINE_PLATFORM_PROFILE_DIR "${CMAKE_CURRENT_LIST_DIR}/platform-profiles")

if (CMAKE_SYSTEM_NAME STREQUAL "Windows")
    set(GENONLINE_PLATFORM_DEFAULT windows)
elseif (CMAKE_SYSTEM_NAME STREQUAL "Darwin")
    set(GENONLINE_PLATFORM_DEFAULT macos)
elseif (CMAKE_SYSTEM_NAME STREQUAL "Linux")
    set(GENONLINE_PLATFORM_DEFAULT linux)
else()
    set(GENONLINE_PLATFORM_DEFAULT "")
endif()

set(GENONLINE_PLATFORM "${GENONLINE_PLATFORM_DEFAULT}" CACHE STRING "Platform profile from cmake/platform-profiles")

file(GLOB GENONLINE_PLATFORM_PROFILE_FILES RELATIVE "${GENONLINE_PLATFORM_PROFILE_DIR}" "${GENONLINE_PLATFORM_PROFILE_DIR}/*.cmake")
string(REPLACE ".cmake" "" GENONLINE_PLATFORM_PROFILES "${GENONLINE_PLATFORM_PROFILE_FILES}")
set_property(CACHE GENONLINE_PLATFORM PROPERTY STRINGS ${GENONLINE_PLATFORM_PROFILES})

if (NOT GENONLINE_PLATFORM IN_LIST GENONLINE_PLATFORM_PROFILES)
    list(JOIN GENONLINE_PLATFORM_PROFILES ", " profiles_text)
    message(FATAL_ERROR "No platform profile '${GENONLINE_PLATFORM}' for ${CMAKE_SYSTEM_NAME}. Set GENONLINE_PLATFORM to one of: ${profiles_text}.")
endif()

function(genonline_platform_use port adapter)
    set_property(GLOBAL PROPERTY "GENONLINE_PLATFORM_${port}" "${adapter}")
endfunction()

# Appends the sources of the adapter that the profile names for the port, else of its Null adapter, to out_var.
# genonline_platform_sources(<port> <out_var> ADAPTER <name> <source>... [ADAPTER <name> <source>...])
function(genonline_platform_sources port out_var)
    get_property(chosen GLOBAL PROPERTY "GENONLINE_PLATFORM_${port}")
    if (NOT chosen)
        set(chosen Null)
    endif()

    set(adapters "")
    set(sources "")
    set(current "")
    set(expect_name FALSE)
    foreach(item IN LISTS ARGN)
        if (item STREQUAL "ADAPTER")
            set(expect_name TRUE)
        elseif (expect_name)
            set(current "${item}")
            list(APPEND adapters "${item}")
            set(expect_name FALSE)
        elseif (current STREQUAL chosen)
            list(APPEND sources "${item}")
        endif()
    endforeach()

    if (NOT chosen IN_LIST adapters)
        list(JOIN adapters ", " adapters_text)
        message(FATAL_ERROR "The ${GENONLINE_PLATFORM} profile names the adapter ${chosen} for ${port}, which has the adapters: ${adapters_text}.")
    endif()

    message(STATUS "genonline_eos platform ${GENONLINE_PLATFORM}: ${port}=${chosen}")
    set(${out_var} ${${out_var}} ${sources} PARENT_SCOPE)
endfunction()

include("${GENONLINE_PLATFORM_PROFILE_DIR}/${GENONLINE_PLATFORM}.cmake")
