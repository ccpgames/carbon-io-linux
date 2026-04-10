# Use local source tree instead of fetching from git.
# Set CARBONCORE_ROOT to the parent directory containing core/ and io/.
if(DEFINED ENV{CARBONCORE_ROOT})
    set(SOURCE_PATH "$ENV{CARBONCORE_ROOT}/core")
else()
    # Default: assume core is a sibling of io, and io is 5 levels up from vcpkg root
    # (io/vendor/github.com/microsoft/vcpkg)
    set(SOURCE_PATH "${VCPKG_ROOT_DIR}/../../../../../core")
    cmake_path(ABSOLUTE_PATH SOURCE_PATH NORMALIZE)
endif()

if(NOT EXISTS "${SOURCE_PATH}/CMakeLists.txt")
    message(FATAL_ERROR "Local carbon-core source not found at ${SOURCE_PATH}. "
        "Ensure the core project is checked out alongside io, or set CARBONCORE_ROOT env var.")
endif()

vcpkg_cmake_configure(
  SOURCE_PATH ${SOURCE_PATH}
  OPTIONS
  -DBUILD_TESTING=OFF
  -DBUILD_DOCUMENTATION=OFF
  -DVCPKG_USE_HOST_TOOLS=ON
  -DVCPKG_HOST_TRIPLET=${HOST_TRIPLET}
  -DCMAKE_BUILD_TYPE=${CARBON_BUILD_TYPE}
)

vcpkg_cmake_install()

vcpkg_cmake_config_fixup()
vcpkg_copy_pdbs()
