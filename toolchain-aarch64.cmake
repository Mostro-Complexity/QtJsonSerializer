# CMake toolchain file for ARM64 cross-compilation

# Target system
set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR aarch64)

# Cross compilers
set(CMAKE_C_COMPILER aarch64-himix100-linux-gcc)
set(CMAKE_CXX_COMPILER aarch64-himix100-linux-g++)

# Target environment
set(CMAKE_FIND_ROOT_PATH /opt/aarch64-himix100-linux)

# Search behavior
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)

# Qt5 paths for cross-compilation
set(Qt5_DIR /home/sdk-2.0.3.0/mpp/sample/thirdparty/qt/qt-everywhere-src-5.15.6/install/lib/cmake/Qt5)
set(Qt5Core_DIR /home/sdk-2.0.3.0/mpp/sample/thirdparty/qt/qt-everywhere-src-5.15.6/install/lib/cmake/Qt5Core)
set(Qt5Gui_DIR /home/sdk-2.0.3.0/mpp/sample/thirdparty/qt/qt-everywhere-src-5.15.6/install/lib/cmake/Qt5Gui)
set(Qt5Widgets_DIR /home/sdk-2.0.3.0/mpp/sample/thirdparty/qt/qt-everywhere-src-5.15.6/install/lib/cmake/Qt5Widgets)

# OpenGL ES2 include paths for cross-compilation
set(OPENGL_INCLUDE_DIR /home/sdk-2.0.3.0/mpp/component/gpu/release/include)
set(OPENGLES2_INCLUDE_DIR /home/sdk-2.0.3.0/mpp/component/gpu/release/include)

# Force set OpenGL paths for Qt5
set(_qt5gui_OPENGL_INCLUDE_DIR ${OPENGL_INCLUDE_DIR})

# C++ Standard
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# Compiler flags
set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -march=armv8-a -I${OPENGL_INCLUDE_DIR}")
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -march=armv8-a -I${OPENGL_INCLUDE_DIR} -std=c++17")

# Standard library paths - more comprehensive
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -I${CMAKE_FIND_ROOT_PATH}/usr/include/c++/4.9.4")
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -I${CMAKE_FIND_ROOT_PATH}/usr/include/c++/4.9.4/aarch64-linux-gnu")
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -I${CMAKE_FIND_ROOT_PATH}/usr/include/aarch64-linux-gnu")
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -I${CMAKE_FIND_ROOT_PATH}/usr/include")
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -I${CMAKE_FIND_ROOT_PATH}/usr/include/c++/4.9.4/backward")
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -I${CMAKE_FIND_ROOT_PATH}/usr/lib/gcc/aarch64-linux-gnu/4.9.4/include")
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -I${CMAKE_FIND_ROOT_PATH}/usr/lib/gcc/aarch64-linux-gnu/4.9.4/include-fixed")

# Linker flags
set(CMAKE_EXE_LINKER_FLAGS "${CMAKE_EXE_LINKER_FLAGS} -Wl,-rpath-link,/home/sdk-2.0.3.0/mpp/sample/thirdparty/qt/qt-everywhere-src-5.15.6/install/lib")
set(CMAKE_SHARED_LINKER_FLAGS "${CMAKE_SHARED_LINKER_FLAGS} -Wl,-rpath-link,/home/sdk-2.0.3.0/mpp/sample/thirdparty/qt/qt-everywhere-src-5.15.6/install/lib")
