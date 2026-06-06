cmake_minimum_required(VERSION 3.20)
project(StarHopper7800
    VERSION 0.1.0
    DESCRIPTION "Atari 7800 game using 7800basic"
    LANGUAGES NONE
)

# BASIC7800_DIR can be provided by:
# 1) -DBASIC7800_DIR=/path/to/7800basic
# 2) environment variable BASIC7800_DIR
# 3) PATH lookup for 7800basic.sh / 7800bas.bat
set(BASIC7800_DIR "" CACHE PATH "Path to 7800basic installation directory")
if(NOT BASIC7800_DIR AND DEFINED ENV{BASIC7800_DIR})
    set(BASIC7800_DIR "$ENV{BASIC7800_DIR}")
endif()

find_program(BASIC7800
    NAMES 7800basic.sh 7800bas.bat
    HINTS ${BASIC7800_DIR}
    DOC "7800basic compiler executable"
)

if(NOT BASIC7800)
    message(FATAL_ERROR
        "7800basic compiler not found. Set BASIC7800_DIR or add 7800basic.sh to PATH."
    )
endif()

message(STATUS "Found 7800basic: ${BASIC7800}")
if(NOT BASIC7800_DIR)
    get_filename_component(BASIC7800_DIR "${BASIC7800}" DIRECTORY)
endif()
if(BASIC7800_DIR)
    message(STATUS "Using BASIC7800_DIR: ${BASIC7800_DIR}")
endif()

set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)
set(BUILD_OUTPUT_DIR ${CMAKE_BINARY_DIR}/output)
file(MAKE_DIRECTORY ${BUILD_OUTPUT_DIR})

function(add_7800basic_target TARGET_NAME SOURCE_FILE)
    get_filename_component(SOURCE_NAME ${SOURCE_FILE} NAME_WE)
    get_filename_component(SOURCE_DIR ${SOURCE_FILE} DIRECTORY)
    get_filename_component(SOURCE_FILENAME ${SOURCE_FILE} NAME)

    set(SOURCE_FULL_PATH ${CMAKE_CURRENT_SOURCE_DIR}/${SOURCE_FILE})
    set(SOURCE_WORK_DIR ${CMAKE_CURRENT_SOURCE_DIR}/${SOURCE_DIR})
    set(OUTPUT_A78 ${BUILD_OUTPUT_DIR}/${SOURCE_NAME}.a78)
    set(OUTPUT_BIN ${BUILD_OUTPUT_DIR}/${SOURCE_NAME}.bin)

    add_custom_command(
        OUTPUT ${OUTPUT_A78} ${OUTPUT_BIN}
        COMMAND ${CMAKE_COMMAND} -E make_directory ${BUILD_OUTPUT_DIR}
        COMMAND ${CMAKE_COMMAND} -E env bas7800dir=${BASIC7800_DIR}
                ${BASIC7800} ${SOURCE_FILENAME}
        COMMAND ${CMAKE_COMMAND} -E copy ${SOURCE_FILENAME}.a78 ${OUTPUT_A78}
        COMMAND ${CMAKE_COMMAND} -E copy ${SOURCE_FILENAME}.bin ${OUTPUT_BIN}
        WORKING_DIRECTORY ${SOURCE_WORK_DIR}
        DEPENDS ${SOURCE_FULL_PATH}
        COMMENT "Compiling 7800basic source: ${SOURCE_FILE}"
        VERBATIM
    )

    add_custom_target(${TARGET_NAME} ALL
        DEPENDS ${OUTPUT_A78} ${OUTPUT_BIN}
    )
endfunction()

if(EXISTS ${CMAKE_SOURCE_DIR}/src/starhopper7800.bas)
    add_7800basic_target(starhopper7800 src/starhopper7800.bas)
else()
    message(WARNING "Expected source file not found: src/starhopper7800.bas")
endif()

add_custom_target(clean-7800
    COMMAND ${CMAKE_COMMAND} -E remove_directory ${BUILD_OUTPUT_DIR}
    COMMAND ${CMAKE_COMMAND} -E make_directory ${BUILD_OUTPUT_DIR}
    COMMENT "Cleaning generated 7800basic artifacts"
)

install(DIRECTORY ${BUILD_OUTPUT_DIR}/
    DESTINATION bin
    FILES_MATCHING
    PATTERN "*.a78"
    PATTERN "*.bin"
)

set(CPACK_PACKAGE_NAME "StarHopper7800")
set(CPACK_PACKAGE_VERSION ${PROJECT_VERSION})
set(CPACK_PACKAGE_DESCRIPTION_SUMMARY ${PROJECT_DESCRIPTION})
set(CPACK_RESOURCE_FILE_README "${CMAKE_SOURCE_DIR}/README.md")
include(CPack)
