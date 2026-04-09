vcpkg_check_linkage(ONLY_DYNAMIC_LIBRARY)

vcpkg_from_git(
    OUT_SOURCE_PATH SOURCE_PATH
    URL             https://github.com/zyzhen/TitanEngine.git
    REF             31f5a5d83f5fe9130b26c3c334cb8dab77925b89
)

# vcpkg_from_git does not recurse submodules, and vcpkg sets
# FETCHCONTENT_FULLY_DISCONNECTED=ON which blocks CMakeLists.txt's
# FetchContent fallback.  Fetch scylla_wrapper_dll explicitly and place
# it where CMakeLists.txt expects it.
vcpkg_from_git(
    OUT_SOURCE_PATH SCYLLA_SOURCE_PATH
    URL             https://bitbucket.org/cypherpunk/scylla_wrapper_dll.git
    REF             4f7892b43dfcf4fda041b03b992541cac1367c2c
)
file(COPY "${SCYLLA_SOURCE_PATH}/" DESTINATION "${SOURCE_PATH}/scylla_wrapper_dll")

vcpkg_cmake_configure(
    SOURCE_PATH "${SOURCE_PATH}"
    OPTIONS
        -DFETCHCONTENT_QUIET=OFF
)

vcpkg_cmake_install()
vcpkg_copy_pdbs()

file(REMOVE_RECURSE "${CURRENT_PACKAGES_DIR}/debug/include")
vcpkg_install_copyright(FILE_LIST "${SOURCE_PATH}/LICENSE")
