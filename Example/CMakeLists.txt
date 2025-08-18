# CMakeList.txt: LearnSomething 的 CMake 项目，在此处包括源代码并定义
# 项目特定的逻辑。
#

set(PROJECT_NAME QtJsonSerializerExample)

# 支持Qt5和Qt6
find_package(Qt5 COMPONENTS Core Widgets QUIET)
if(NOT Qt5_FOUND)
    find_package(Qt6 COMPONENTS Core Widgets REQUIRED)
    set(QT_VERSION_MAJOR 6)
    set(QT_CORE_LIB Qt6::Core)
    set(QT_WIDGETS_LIB Qt6::Widgets)
    set(QT_CORE_PRIVATE_LIB Qt6::CorePrivate)
else()
    set(QT_VERSION_MAJOR 5)
    set(QT_CORE_LIB Qt5::Core)
    set(QT_WIDGETS_LIB Qt5::Widgets)
    set(QT_CORE_PRIVATE_LIB Qt5::CorePrivate)
endif()

# 将源代码添加到此项目的可执行文件。
file(GLOB_RECURSE headers "${CMAKE_CURRENT_SOURCE_DIR}/*.h"
    "${CMAKE_CURRENT_SOURCE_DIR}/*.hpp"
)
file(GLOB_RECURSE sources "${CMAKE_CURRENT_SOURCE_DIR}/*.c"
    "${CMAKE_CURRENT_SOURCE_DIR}/*.cpp"
)
list(APPEND all_files ${headers} ${sources})

add_executable(${PROJECT_NAME} ${all_files})

target_include_directories(
    ${PROJECT_NAME} 
    PRIVATE $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>
            $<BUILD_INTERFACE:${CMAKE_CURRENT_BINARY_DIR}>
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
    PUBLIC ${QT_CORE_LIB} ${QT_WIDGETS_LIB} ${QT_CORE_PRIVATE_LIB}
)

# 添加OpenGL ES2库链接
if(DEFINED ENV{CROSS_COMPILE})
    target_link_libraries(${PROJECT_NAME} 
        PRIVATE 
        -Wl,-rpath-link,/home/sdk-2.0.3.0/mpp/component/gpu/release/lib
        -L/home/sdk-2.0.3.0/mpp/component/gpu/release/lib
        -lGLESv2
        -lmali
    )
endif()

target_link_libraries(${PROJECT_NAME} 
    PRIVATE QtJsonSerializer::QtJsonSerializer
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

# if (CMAKE_VERSION VERSION_GREATER 3.12)
#   set_property(TARGET ${PROJECT_NAME} PROPERTY CXX_STANDARD 23)
# endif()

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
    # copy other dependency
    add_custom_command(
        TARGET ${PROJECT_NAME}
        POST_BUILD
        COMMAND
        ${CMAKE_COMMAND} -E copy_if_different $<TARGET_RUNTIME_DLLS:${PROJECT_NAME}>
        $<TARGET_FILE_DIR:${PROJECT_NAME}>
        COMMAND_EXPAND_LISTS
    )
endif()


# TODO: 如有需要，请添加测试并安装目标。
