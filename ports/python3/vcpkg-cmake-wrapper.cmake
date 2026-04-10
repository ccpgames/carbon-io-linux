# For very old ports whose upstream do not properly set the minimum CMake version.
cmake_policy(SET CMP0012 NEW)
cmake_policy(SET CMP0057 NEW)
cmake_policy(SET CMP0094 NEW)

if(@PythonFinder_NO_OVERRIDE@)
    _find_package(${ARGS})
    return()
endif()

# Force FindPython to determine python artifact location relative to prebuilt binary installation
find_program(@PythonFinder_PREFIX@_EXECUTABLE python
        REQUIRED
        ONLY_CMAKE_FIND_ROOT_PATH
)

# Resolve the vcpkg prefix from the executable location
get_filename_component(_@PythonFinder_PREFIX@_PREFIX "${@PythonFinder_PREFIX@_EXECUTABLE}/../../.." ABSOLUTE)

# Force FindPython to use vcpkg's include/library paths instead of system Python.
# Setting ROOT_DIR alone is insufficient when a system python3-config is on PATH.
file(GLOB _@PythonFinder_PREFIX@_INCLUDE_CANDIDATES "${_@PythonFinder_PREFIX@_PREFIX}/include/python*")
list(GET _@PythonFinder_PREFIX@_INCLUDE_CANDIDATES 0 _@PythonFinder_PREFIX@_INC)
set(_@PythonFinder_PREFIX@_INCLUDE_DIR "${_@PythonFinder_PREFIX@_INC}" CACHE INTERNAL "" FORCE)

file(GLOB _@PythonFinder_PREFIX@_LIB_CANDIDATES "${_@PythonFinder_PREFIX@_PREFIX}/lib/libpython3*.so")
# Prefer the versioned .so (e.g. libpython3.12.so) over the plain libpython3.so
list(FILTER _@PythonFinder_PREFIX@_LIB_CANDIDATES EXCLUDE REGEX "libpython3\\.so$")
if(_@PythonFinder_PREFIX@_LIB_CANDIDATES)
    list(GET _@PythonFinder_PREFIX@_LIB_CANDIDATES 0 _@PythonFinder_PREFIX@_LIB)
    set(_@PythonFinder_PREFIX@_LIBRARY_RELEASE "${_@PythonFinder_PREFIX@_LIB}" CACHE INTERNAL "" FORCE)
endif()

# Invoke FindPython
_find_package(${ARGS})

if (DEFINED @PythonFinder_PREFIX@_STDLIB)
    # The standard library path may need normalizing
    cmake_path(NORMAL_PATH @PythonFinder_PREFIX@_STDLIB OUTPUT_VARIABLE @PythonFinder_PREFIX@_STDLIB)
endif ()

if(@VCPKG_LIBRARY_LINKAGE@ STREQUAL static)
    # Prebuilt binaries do not provide a static library
    message(FATAL_ERROR "Static linkage is not supported against @PORT@")
endif()
