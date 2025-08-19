# CMakeList.txt: LearnSomething 的 CMake 项目，在此处包括源代码并定义
# 项目特定的逻辑。
#

set(PROJECT_NAME QtJsonSerializer)

# Set global C++17 standard first
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# Add nonstd library
add_subdirectory(nonstd)

# 支持Qt5和Qt6
find_package(Qt5 COMPONENTS Core Widgets Gui QUIET)
if(NOT Qt5_FOUND)
    find_package(Qt6 COMPONENTS Core Widgets Gui REQUIRED)
    set(QT_VERSION_MAJOR 6)
    set(QT_WIDGETS_LIB Qt6::Widgets)
    set(QT_CORE_LIB Qt6::Core)
    set(QT_GUI_LIB Qt6::Gui)
    set(QT_CORE_PRIVATE_LIB Qt6::CorePrivate)
    set(QT_WIDGETS_DEFINITIONS ${Qt6Widgets_DEFINITIONS})
else()
    set(QT_VERSION_MAJOR 5)
    set(QT_WIDGETS_LIB Qt5::Widgets)
    set(QT_CORE_LIB Qt5::Core)
    set(QT_GUI_LIB Qt5::Gui)
    set(QT_CORE_PRIVATE_LIB Qt5::CorePrivate)
    set(QT_WIDGETS_DEFINITIONS ${Qt5Widgets_DEFINITIONS})
endif()

# 将源代码添加到此项目的可执行文件。
file(GLOB_RECURSE headers "${CMAKE_CURRENT_SOURCE_DIR}/*.h"
    "${CMAKE_CURRENT_SOURCE_DIR}/*.hpp"
)
file(GLOB_RECURSE sources "${CMAKE_CURRENT_SOURCE_DIR}/*.c"
    "${CMAKE_CURRENT_SOURCE_DIR}/*.cpp"
)
list(APPEND all_files ${headers} ${sources})

# 支持静态链接和动态链接
option(BUILD_SHARED_LIBS "Build shared libraries" OFF)

if(BUILD_SHARED_LIBS)
    add_library(${PROJECT_NAME} SHARED ${all_files})
else()
    add_library(${PROJECT_NAME} STATIC ${all_files})
endif()

add_library(${PROJECT_NAME}::${PROJECT_NAME} ALIAS ${PROJECT_NAME})

target_include_directories(
    ${PROJECT_NAME} 
    PUBLIC $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>
            $<BUILD_INTERFACE:${CMAKE_CURRENT_BINARY_DIR}>
            $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/QtJsonSerializer>
)

target_compile_definitions(
    ${PROJECT_NAME} PRIVATE ${QT_WIDGETS_DEFINITIONS} QT_BUILD_JSONSERIALIZER_LIB
)

if(WIN32)
    if(CMAKE_CXX_COMPILER_ID MATCHES "Clang" AND CMAKE_CXX_SIMULATE_ID MATCHES "MSVC")
        # 使用的是Clang for MSVC
    else()
        target_compile_options(${PROJECT_NAME} PRIVATE /bigobj)
    endif()
endif()

target_link_libraries(${PROJECT_NAME} 
    PUBLIC ${QT_CORE_LIB} ${QT_WIDGETS_LIB} ${QT_GUI_LIB} ${QT_CORE_PRIVATE_LIB}
    PUBLIC nonstd
)

# set qt moc sources
if(QT_VERSION_MAJOR EQUAL 6)
    qt_wrap_cpp(
        PROJECT_NAME_MOC
        ${headers}
        TARGET
        ${PROJECT_NAME}
        OPTIONS
        --no-notes # Don't display a note for the headers which don't produce a
                    # moc_*.cpp
    )
else()
    qt5_wrap_cpp(
        PROJECT_NAME_MOC
        ${headers}
        TARGET
        ${PROJECT_NAME}
        OPTIONS
        --no-notes # Don't display a note for the headers which don't produce a
                    # moc_*.cpp
    )
endif()

# add qt moc sources
target_sources(${PROJECT_NAME} PRIVATE ${PROJECT_NAME_MOC})

# Set C++17 standard for QtJsonSerializer
set_property(TARGET ${PROJECT_NAME} PROPERTY CXX_STANDARD 17)
set_property(TARGET ${PROJECT_NAME} PROPERTY CXX_STANDARD_REQUIRED ON)
set_property(TARGET ${PROJECT_NAME} PROPERTY CXX_EXTENSIONS OFF)

# copy qt dependency - 只在Windows下执行windeployqt
if(WIN32)
    if(QT_VERSION_MAJOR EQUAL 6)
        add_custom_command(
            TARGET ${PROJECT_NAME}
            POST_BUILD
            COMMAND Qt6::windeployqt "--no-translations"
                    $<TARGET_FILE:${PROJECT_NAME}>
            WORKING_DIRECTORY $<TARGET_FILE_DIR:${PROJECT_NAME}>
        )
    else()
        add_custom_command(
            TARGET ${PROJECT_NAME}
            POST_BUILD
            COMMAND Qt5::windeployqt "--no-translations"
                    $<TARGET_FILE:${PROJECT_NAME}>
            WORKING_DIRECTORY $<TARGET_FILE_DIR:${PROJECT_NAME}>
        )
    endif()

    add_custom_command(
        TARGET ${PROJECT_NAME}
        POST_BUILD
        COMMAND
        ${CMAKE_COMMAND} -E copy_if_different $<TARGET_RUNTIME_DLLS:${PROJECT_NAME}>
        $<TARGET_FILE_DIR:${PROJECT_NAME}>
        COMMAND_EXPAND_LISTS
    )
endif()

include(GNUInstallDirs)
install( 
    TARGETS ${PROJECT_NAME}
    EXPORT ${PROJECT_NAME}Targets
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
    INCLUDES DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}
)

# 为静态库设置输出名称
if(NOT BUILD_SHARED_LIBS)
    set_target_properties(${PROJECT_NAME} PROPERTIES
        OUTPUT_NAME "${PROJECT_NAME}-static"
    )
endif()

install(
    EXPORT ${PROJECT_NAME}Targets
    DESTINATION cmake/${PROJECT_NAME}
    NAMESPACE ${PROJECT_NAME}::
    FILE ${PROJECT_NAME}Targets.cmake # Not sure if this is still needed
)

install(
    DIRECTORY QtJsonSerializer/
    DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}
)

