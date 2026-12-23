# SPDX-License-Identifier: MIT
# Checks the dynamic dependencies of the Linux plugin library.
#
# cmake -DREADELF=<readelf> -DPLUGIN=<path of genonline_eos.so> -DEOS_FILE=<EOS library file name> -P CheckPluginDependencies.cmake
#
# The plugin needs only glibc and the EOS library, because libstdc++ and libgcc are linked in statically, and it finds
# the EOS library in its own folder through the run path $ORIGIN.

cmake_minimum_required(VERSION 3.19)

foreach(required READELF PLUGIN EOS_FILE)
    if (NOT DEFINED ${required} OR "${${required}}" STREQUAL "")
        message(FATAL_ERROR "${required} is required")
    endif()
endforeach()

execute_process(COMMAND "${READELF}" -d "${PLUGIN}" OUTPUT_VARIABLE dynamic RESULT_VARIABLE result ERROR_VARIABLE error)
if (NOT result EQUAL 0)
    message(FATAL_ERROR "${READELF} -d ${PLUGIN} failed: ${error}")
endif()

string(REGEX MATCHALL "\\(NEEDED\\)[^\n]*\\[[^]\n]*\\]" neededLines "${dynamic}")
set(needed "")
foreach(line IN LISTS neededLines)
    string(REGEX REPLACE ".*\\[([^]]*)\\]$" "\\1" library "${line}")
    list(APPEND needed "${library}")
endforeach()

set(runPath "")
if (dynamic MATCHES "\\((RUNPATH|RPATH)\\)[^\n]*\\[([^]\n]*)\\]")
    set(runPath "${CMAKE_MATCH_2}")
endif()

set(failures "")
foreach(library IN LISTS needed)
    if (library MATCHES "^(libstdc\\+\\+|libgcc_s)")
        list(APPEND failures "${library} is needed at run time but must be linked in statically")
    elseif (NOT library STREQUAL EOS_FILE AND NOT library MATCHES "^(libc|libm|libdl|libpthread|librt|ld-linux[-a-z0-9_]*)\\.so")
        list(APPEND failures "${library} is needed but is neither glibc nor the EOS library")
    endif()
endforeach()
list(FIND needed "${EOS_FILE}" eosIndex)
if (eosIndex EQUAL -1)
    list(APPEND failures "${EOS_FILE} is not needed")
endif()
if (NOT runPath STREQUAL "$ORIGIN")
    list(APPEND failures "the run path is '${runPath}', not $ORIGIN")
endif()

if (failures)
    list(JOIN failures "\n  " text)
    message(FATAL_ERROR "The dependencies of ${PLUGIN} are wrong:\n  ${text}")
endif()
list(JOIN needed ", " neededText)
message(STATUS "${PLUGIN} needs ${neededText} with run path ${runPath}")
