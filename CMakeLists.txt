cmake_minimum_required(VERSION 3.21)

list(APPEND CMAKE_MODULE_PATH ${CMAKE_CURRENT_LIST_DIR}/Cmake)
include(vcpkg)

# Cross-compilation support
if(DEFINED ENV{CROSS_COMPILE})
    set(CMAKE_SYSTEM_NAME Linux)
    set(CMAKE_SYSTEM_PROCESSOR aarch64)
    
    # Specify the cross compiler
    if(DEFINED ENV{CC})
        set(CMAKE_C_COMPILER $ENV{CC})
    else()
        set(CMAKE_C_COMPILER aarch64-himix100-linux-gcc)
    endif()
    
    if(DEFINED ENV{CXX})
        set(CMAKE_CXX_COMPILER $ENV{CXX})
    else()
        set(CMAKE_CXX_COMPILER aarch64-himix100-linux-g++)
    endif()
    
    # Where is the target environment
    if(DEFINED ENV{SYSROOT})
        set(CMAKE_FIND_ROOT_PATH $ENV{SYSROOT})
    else()
        set(CMAKE_FIND_ROOT_PATH /opt/aarch64-himix100-linux)
    endif()
    
    # Search for programs in the build host directories
    set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
    # Search for libraries and headers in the target directories
    set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
    set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
    
    # Qt5 cross-compilation paths
    if(DEFINED ENV{QT5_CROSS_ROOT})
        set(Qt5_DIR $ENV{QT5_CROSS_ROOT}/lib/cmake/Qt5)
        set(Qt5Core_DIR $ENV{QT5_CROSS_ROOT}/lib/cmake/Qt5Core)
        set(Qt5Gui_DIR $ENV{QT5_CROSS_ROOT}/lib/cmake/Qt5Gui)
        set(Qt5Widgets_DIR $ENV{QT5_CROSS_ROOT}/lib/cmake/Qt5Widgets)
    endif()
endif()

# Enable compile commands export for IDE support
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)
set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib)
set(CMAKE_INSTALL_PREFIX ${CMAKE_BINARY_DIR}/install)

# OpenGL ES2 configuration for cross-compilation
if(DEFINED ENV{CROSS_COMPILE})
    set(OPENGL_INCLUDE_DIR /home/sdk-2.0.3.0/mpp/component/gpu/release/include)
    set(OPENGLES2_INCLUDE_DIR /home/sdk-2.0.3.0/mpp/component/gpu/release/include)
    
    # Add include directories
    include_directories(${OPENGL_INCLUDE_DIR})
    message(STATUS "OPENGL_INCLUDE_DIR: ${OPENGL_INCLUDE_DIR}")
    
    # Set CMake variables for Qt5 to find OpenGL headers
    set(CMAKE_PREFIX_PATH ${CMAKE_PREFIX_PATH} ${OPENGL_INCLUDE_DIR})
endif()

set(PROJECT_NAME QtJsonSerializer)

project(${PROJECT_NAME})

add_subdirectory("Source")
add_subdirectory("Example")

include(CMakePackageConfigHelpers)
configure_package_config_file( 
    "Config.cmake.in" 
    "${PROJECT_NAME}Config.cmake"
    INSTALL_DESTINATION cmake/${PROJECT_NAME}
)

write_basic_package_version_file(
    ${CMAKE_CURRENT_BINARY_DIR}/${PROJECT_NAME}ConfigVersion.cmake
    VERSION 1.0.0
    COMPATIBILITY SameMajorVersion
)

### Install Config and ConfigVersion files
install(
    FILES "${CMAKE_CURRENT_BINARY_DIR}/${PROJECT_NAME}Config.cmake"
          "${CMAKE_CURRENT_BINARY_DIR}/${PROJECT_NAME}ConfigVersion.cmake"
    DESTINATION "."
)
