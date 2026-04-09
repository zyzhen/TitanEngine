# TitanEngine vcpkg portfile
#
# FIRST-TIME SETUP
# ─────────────────
# 1. Push a tag matching the version (e.g. "v2.0.3") to your GitHub repo,
#    OR leave HEAD_REF to always track the latest master commit.
#
# 2. The first `vcpkg install` with SHA512 set to "0" will fail and print
#    the correct hash — paste it in place of "0" below.
#
# USAGE AS OVERLAY PORT
# ──────────────────────
#   vcpkg install titanengine \
#       --overlay-ports=<path-to-TitanEngine>/ports
#
# TitanEngine is a DLL-only library on Windows.
vcpkg_check_linkage(ONLY_DYNAMIC_LIBRARY)

# Use local source tree when installed as an overlay port.
# The port lives in <repo>/ports/titanengine, so the repo root is two levels up.
set(SOURCE_PATH "${CMAKE_CURRENT_LIST_DIR}/../..")

# The scylla_wrapper_dll git submodule is not fetched by vcpkg_from_github.
# CMakeLists.txt uses FetchContent as a fallback, so we allow network access
# during the configure step by explicitly leaving FETCHCONTENT_FULLY_DISCONNECTED
# unset (vcpkg does not set it by default).

vcpkg_cmake_configure(
    SOURCE_PATH "${SOURCE_PATH}"
    OPTIONS
        # Suppress the FetchContent deprecation noise on CMake ≥ 3.30
        -DFETCHCONTENT_QUIET=OFF
)

vcpkg_cmake_install()
vcpkg_copy_pdbs()

# Remove the redundant debug/include tree that vcpkg_cmake_install creates
file(REMOVE_RECURSE "${CURRENT_PACKAGES_DIR}/debug/include")

# Install copyright
vcpkg_install_copyright(FILE_LIST "${SOURCE_PATH}/LICENSE")
