# Use local source tree instead of fetching from git.
# Set CARBONCORE_ROOT to the parent directory containing scheduler/ and io/.
if(DEFINED ENV{CARBONCORE_ROOT})
    set(SOURCE_PATH "$ENV{CARBONCORE_ROOT}/scheduler")
else()
    # Default: scheduler is a sibling of io, and vcpkg root is at
    # io/vendor/github.com/microsoft/vcpkg (5 levels deep)
    set(SOURCE_PATH "${VCPKG_ROOT_DIR}/../../../../../scheduler")
    cmake_path(ABSOLUTE_PATH SOURCE_PATH NORMALIZE)
endif()

if(NOT EXISTS "${SOURCE_PATH}/CMakeLists.txt")
    message(FATAL_ERROR "Local carbon-scheduler source not found at ${SOURCE_PATH}. "
        "Ensure the scheduler project is checked out alongside io, or set CARBONCORE_ROOT env var.")
endif()

vcpkg_cmake_configure(
  SOURCE_PATH ${SOURCE_PATH}
  OPTIONS
    -DBUILD_TESTING=OFF
    -DBUILD_DOCUMENTATION=OFF
    -DCMAKE_BUILD_TYPE=${CARBON_BUILD_TYPE}
)

vcpkg_cmake_install()

vcpkg_cmake_config_fixup()
vcpkg_copy_pdbs()
