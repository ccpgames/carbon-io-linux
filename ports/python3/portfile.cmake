string(REGEX MATCH "^([0-9]+)\\.([0-9]+)\\.([0-9]+)" PYTHON_VERSION "${VERSION}")
set(PYTHON_VERSION_MAJOR "${CMAKE_MATCH_1}")
set(PYTHON_VERSION_MINOR "${CMAKE_MATCH_2}")
set(PYTHON_VERSION_PATCH "${CMAKE_MATCH_3}")

function(_generate_finder)
    cmake_parse_arguments(PythonFinder "NO_OVERRIDE" "DIRECTORY;PREFIX" "" ${ARGN})
    configure_file(
            "${CMAKE_CURRENT_LIST_DIR}/vcpkg-cmake-wrapper.cmake"
            "${CURRENT_PACKAGES_DIR}/share/${PythonFinder_DIRECTORY}/vcpkg-cmake-wrapper.cmake"
            @ONLY
    )
endfunction()

# Generate wrappers which overwrite FindPython behavior
_generate_finder(DIRECTORY "python3" PREFIX "Python3")
_generate_finder(DIRECTORY "python" PREFIX "Python")

if(VCPKG_TARGET_IS_LINUX)
    # Install from local CPython build
    # Adjust CPYTHON_ROOT to point to your local CPython build directory
    if(DEFINED ENV{CPYTHON_ROOT})
        set(CPYTHON_ROOT "$ENV{CPYTHON_ROOT}")
    else()
        set(CPYTHON_ROOT "${CMAKE_CURRENT_LIST_DIR}/../../../cpython")
        cmake_path(ABSOLUTE_PATH CPYTHON_ROOT NORMALIZE)
    endif()

    if(NOT EXISTS "${CPYTHON_ROOT}/python")
        message(FATAL_ERROR "Local CPython build not found at ${CPYTHON_ROOT}. Build CPython first or set CPYTHON_ROOT environment variable.")
    endif()

    # Install headers
    file(COPY "${CPYTHON_ROOT}/Include/"
            DESTINATION "${CURRENT_PACKAGES_DIR}/include/python${PYTHON_VERSION_MAJOR}.${PYTHON_VERSION_MINOR}"
            FILES_MATCHING PATTERN *.h
    )
    # pyconfig.h is generated outside of Include/
    if(EXISTS "${CPYTHON_ROOT}/pyconfig.h")
        file(COPY "${CPYTHON_ROOT}/pyconfig.h"
                DESTINATION "${CURRENT_PACKAGES_DIR}/include/python${PYTHON_VERSION_MAJOR}.${PYTHON_VERSION_MINOR}"
        )
    endif()

    # Install shared libraries
    file(GLOB PYTHON_SHARED_LIBS "${CPYTHON_ROOT}/libpython3*.so*")
    file(COPY ${PYTHON_SHARED_LIBS} DESTINATION ${CURRENT_PACKAGES_DIR}/lib)

    # Install python executable
    file(COPY "${CPYTHON_ROOT}/python" DESTINATION ${CURRENT_PACKAGES_DIR}/tools/${PORT}
         FILE_PERMISSIONS OWNER_READ OWNER_WRITE OWNER_EXECUTE GROUP_READ GROUP_EXECUTE WORLD_READ WORLD_EXECUTE)

    # Install standard library
    file(COPY "${CPYTHON_ROOT}/Lib/"
            DESTINATION "${CURRENT_PACKAGES_DIR}/lib/python${PYTHON_VERSION_MAJOR}.${PYTHON_VERSION_MINOR}"
    )

    # Install extension modules (resolve symlinks so we copy actual files, not broken links)
    file(GLOB PYTHON_EXTENSIONS "${CPYTHON_ROOT}/build/lib.linux-*/*.so")
    foreach(_ext ${PYTHON_EXTENSIONS})
        file(REAL_PATH "${_ext}" _ext_resolved)
        get_filename_component(_ext_name "${_ext}" NAME)
        file(COPY "${_ext_resolved}"
                DESTINATION "${CURRENT_PACKAGES_DIR}/lib/python${PYTHON_VERSION_MAJOR}.${PYTHON_VERSION_MINOR}/lib-dynload"
        )
        # Rename to the expected module name if the resolved path differs
        get_filename_component(_resolved_name "${_ext_resolved}" NAME)
        if(NOT "${_resolved_name}" STREQUAL "${_ext_name}")
            file(RENAME
                "${CURRENT_PACKAGES_DIR}/lib/python${PYTHON_VERSION_MAJOR}.${PYTHON_VERSION_MINOR}/lib-dynload/${_resolved_name}"
                "${CURRENT_PACKAGES_DIR}/lib/python${PYTHON_VERSION_MAJOR}.${PYTHON_VERSION_MINOR}/lib-dynload/${_ext_name}"
            )
        endif()
    endforeach()
else()
    message(FATAL_ERROR "This overlay port is only for Linux. Other platforms should use the vcpkg-registry python3 port.")
endif()

file(INSTALL "${CMAKE_CURRENT_LIST_DIR}/copyright" DESTINATION "${CURRENT_PACKAGES_DIR}/share/${PORT}")
