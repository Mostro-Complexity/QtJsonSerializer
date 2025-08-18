include(FetchContent)

option(WRITE_BINARY_CACHE "Enable build CMakeProject1 3rd-party" ON)

set(USE_VCPKG_AS_SUBMODULE ON CACHE BOOL "Whether to use vcpkg as a submodule")
set(vcpkg_ROOT_DIR ${CMAKE_SOURCE_DIR}/third_party/vcpkg)
set(vcpkg_TAG 2025.07.25)
set(vcpkg_BINARY_CACHE_ARCHIVE "binary_cache.tar.gz")

if(USE_VCPKG_AS_SUBMODULE)
    message(STATUS "Fetching vcpkg as submodule")
    if(NOT EXISTS ${vcpkg_ROOT_DIR})
        execute_process(
            COMMAND git clone https://github.com/microsoft/vcpkg.git --branch=${vcpkg_TAG} ${vcpkg_ROOT_DIR}
        )
    else()
        execute_process(COMMAND git fetch WORKING_DIRECTORY ${vcpkg_ROOT_DIR})
        execute_process(COMMAND git checkout ${vcpkg_TAG} WORKING_DIRECTORY ${vcpkg_ROOT_DIR})
    endif()
    message(STATUS "Fetched vcpkg as submodule")
    set(CMAKE_TOOLCHAIN_FILE ${vcpkg_ROOT_DIR}/scripts/buildsystems/vcpkg.cmake
        CACHE STRING "vcpkg toolchain file"
    )
    if(MSVC)
        set(VCPKG_TARGET_TRIPLET "x64-windows" CACHE STRING "vcpkg triplet")
    elseif(LINUX)
        set(VCPKG_TARGET_TRIPLET "x64-linux-dynamic" CACHE STRING "vcpkg triplet")
    endif()
    set(VCPKG_INSTALLED_DIR ${CMAKE_SOURCE_DIR}/third_party/vcpkg_installed)
    set(VCPKG_MAX_CONCURRENCY 22)
    set(VCPKG_BINARY "${vcpkg_ROOT_DIR}/vcpkg")
    set(VCPKG_BOOTSTRAP_SCRIPT "${vcpkg_ROOT_DIR}/bootstrap-vcpkg.sh")
    
    if(WRITE_BINARY_CACHE)
        # ¥¥Ω®Vcpkg“¿¿µŒƒº˛º–
        set(BINARY_CACHE_DIR ${CMAKE_HOME_DIRECTORY}/bcache)
        file(MAKE_DIRECTORY ${BINARY_CACHE_DIR})
        message("Maked a binary cache directory: ${BINARY_CACHE_DIR}")

        set(VCPKG_INSTALL_OPTIONS "--binarysource=files,${BINARY_CACHE_DIR},write")
    elseif(EXISTS ${BINARY_CACHE_DIR})
        if(NOT is_folder_empty(${BINARY_CACHE_DIR}))
            # …Ë÷√Vcpkg“¿¿µ¬∑æ∂
            get_filename_component(
                BINARY_CACHE_DIR "${CMAKE_SOURCE_DIR}/binary_cache" REALPATH
            )

            # Ω‚—πVcpkg“¿¿µ
            execute_process( # —πÀı£∫tar czf  binary_cache.tar.gz ./binary_cache/
                COMMAND ${CMAKE_COMMAND} -E tar -xf ${vcpkg_BINARY_CACHE_ARCHIVE}
                WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}
            )

        endif()
    endif()
    
    # set(VCPKG_INSTALL_OPTIONS "--binarysource=files,${BINARY_CACHE_DIR},read --x-abi-tools-use-exact-versions --only-binarycaching")
    if(NOT EXISTS ${VCPKG_BINARY})
        execute_process(COMMAND "${VCPKG_BOOTSTRAP_SCRIPT}")
    endif()

endif()
