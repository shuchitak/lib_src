cmake_minimum_required(VERSION 3.21)
include($ENV{XMOS_CMAKE_PATH}/xcommon.cmake)

if(NOT BUILD_NATIVE)
project(vpu_rat_48t_test)

message(STATUS "CMAKE_C_COMPILER_VERSION = ${CMAKE_C_COMPILER_VERSION}")

if(CMAKE_C_COMPILER_VERSION VERSION_EQUAL "3.6.0") # XS3 (XTC 15.3.1)
    set(APP_HW_TARGET XK-EVK-XU316)
    set(APP_PCA_ENABLE ON)
    set(APP_COMPILER_FLAGS      "-g"
                                "-O3"
    )
    file( GLOB_RECURSE APP_ASM_SRCS RELATIVE ${CMAKE_CURRENT_LIST_DIR}
                                  "${CMAKE_CURRENT_LIST_DIR}/src/xs3_asm/*.S" )
else()
    set(APP_HW_TARGET       XK-EVK-XU416)
    set(COMMON_COMPILER_FLAGS   -O3
                                -g
                                -lxc
                                -Wno-fptrgroup
                                -Wno-format)
    file( GLOB_RECURSE APP_ASM_SRCS RELATIVE ${CMAKE_CURRENT_LIST_DIR}
                                  "${CMAKE_CURRENT_LIST_DIR}/src/vx4_asm/*.S" )
endif()

set(XMOS_SANDBOX_DIR ${CMAKE_CURRENT_LIST_DIR}/../../../../)

XMOS_REGISTER_APP()
endif()
