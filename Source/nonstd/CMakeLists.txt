cmake_minimum_required(VERSION 3.16)

# Create interface library for nonstd (header-only library)
add_library(nonstd INTERFACE)

# Set include directories - use relative path to avoid source directory prefix issues
target_include_directories(nonstd INTERFACE
    $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>
    $<INSTALL_INTERFACE:include>
)

# Add header files (optional, for documentation purposes)
set(NONSTD_HEADERS
    optional.hpp
    variant.hpp
)

# Set properties for the interface library
# Note: INTERFACE_INCLUDE_DIRECTORIES is now handled by target_include_directories above

# Install configuration for nonstd
install(TARGETS nonstd
    EXPORT nonstdTargets
    INCLUDES DESTINATION include
)

# Install headers
install(FILES ${NONSTD_HEADERS}
    DESTINATION include/nonstd
)

# Install export set
install(EXPORT nonstdTargets
    DESTINATION cmake/nonstd
    NAMESPACE nonstd::
    FILE nonstdTargets.cmake
)
