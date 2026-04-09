cmake_minimum_required(VERSION 3.16)
project(TitanEngine VERSION 2.0.3 LANGUAGES CXX RC)

if(NOT WIN32)
    message(FATAL_ERROR "TitanEngine only supports Windows.")
endif()
if(NOT MSVC)
    message(FATAL_ERROR "TitanEngine requires the MSVC compiler.")
endif()

include(GNUInstallDirs)
include(CMakePackageConfigHelpers)

# ── Architecture suffix (x86 / x64) ──────────────────────────────────────────
if(CMAKE_SIZEOF_VOID_P EQUAL 8)
    set(TITAN_ARCH_SUFFIX "x64")
else()
    set(TITAN_ARCH_SUFFIX "x86")
endif()

# ── Locate scylla_wrapper_dll submodule ───────────────────────────────────────
# Prefer the git submodule at scylla_wrapper_dll/; fall back to FetchContent so
# that vcpkg (which does a plain clone without --recurse-submodules) still works.
set(_SCYLLA_LOCAL "${CMAKE_CURRENT_SOURCE_DIR}/scylla_wrapper_dll/scylla_wrapper")

if(EXISTS "${_SCYLLA_LOCAL}/scylla_wrapper.cpp")
    set(SCYLLA_DIR "${_SCYLLA_LOCAL}")
else()
    message(STATUS
        "scylla_wrapper_dll submodule not initialised — "
        "fetching from Bitbucket via FetchContent.")
    include(FetchContent)
    FetchContent_Declare(scylla_wrapper_dll
        GIT_REPOSITORY "https://bitbucket.org/cypherpunk/scylla_wrapper_dll.git"
        GIT_TAG        master
        GIT_SHALLOW    TRUE
    )
    FetchContent_GetProperties(scylla_wrapper_dll)
    if(NOT scylla_wrapper_dll_POPULATED)
        FetchContent_Populate(scylla_wrapper_dll)
    endif()
    # The Bitbucket repo root contains a scylla_wrapper/ subdirectory
    set(SCYLLA_DIR "${scylla_wrapper_dll_SOURCE_DIR}/scylla_wrapper")
endif()

# ── scylla_wrapper  (built as a static lib, just like Release-Lib in .vcxproj) ─
add_library(scylla_wrapper STATIC
    "${SCYLLA_DIR}/ApiReader.cpp"
    "${SCYLLA_DIR}/Architecture.cpp"
    "${SCYLLA_DIR}/DeviceNameResolver.cpp"
    "${SCYLLA_DIR}/dllmain.cpp"
    "${SCYLLA_DIR}/IATReferenceScan.cpp"
    "${SCYLLA_DIR}/IATSearch.cpp"
    "${SCYLLA_DIR}/ImportRebuilder.cpp"
    "${SCYLLA_DIR}/NativeWinApi.cpp"
    "${SCYLLA_DIR}/PeParser.cpp"
    "${SCYLLA_DIR}/ProcessAccessHelp.cpp"
    "${SCYLLA_DIR}/ProcessLister.cpp"
    "${SCYLLA_DIR}/scylla_wrapper.cpp"
    "${SCYLLA_DIR}/stdafx.cpp"
    "${SCYLLA_DIR}/StringConversion.cpp"
    "${SCYLLA_DIR}/SystemInformation.cpp"
    "${SCYLLA_DIR}/Thunks.cpp"
)

target_include_directories(scylla_wrapper PRIVATE "${SCYLLA_DIR}")

target_compile_definitions(scylla_wrapper PRIVATE
    WIN32 _WINDOWS _USRDLL SCYLLA_WRAPPER_EXPORTS UNICODE _UNICODE
    $<$<CONFIG:Debug>:_DEBUG>
    $<$<NOT:$<CONFIG:Debug>>:NDEBUG>
)

target_compile_options(scylla_wrapper PRIVATE /W3)

# scylla_wrapper ships its own copy of distorm
target_link_libraries(scylla_wrapper PRIVATE
    "${SCYLLA_DIR}/distorm_${TITAN_ARCH_SUFFIX}.lib"
    psapi
)

# ── TitanEngine  (the main DLL) ───────────────────────────────────────────────
set(TE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/TitanEngine")

add_library(TitanEngine SHARED
    "${TE_DIR}/Global.Breakpoints.cpp"
    "${TE_DIR}/Global.Debugger.cpp"
    "${TE_DIR}/Global.Engine.Context.cpp"
    "${TE_DIR}/Global.Engine.cpp"
    "${TE_DIR}/Global.Engine.GUI.cpp"
    "${TE_DIR}/Global.Engine.Hash.cpp"
    "${TE_DIR}/Global.Engine.Hider.cpp"
    "${TE_DIR}/Global.Engine.Hook.cpp"
    "${TE_DIR}/Global.Engine.Importer.cpp"
    "${TE_DIR}/Global.Engine.Simplification.cpp"
    "${TE_DIR}/Global.Engine.Threading.cpp"
    "${TE_DIR}/Global.Garbage.cpp"
    "${TE_DIR}/Global.Handle.cpp"
    "${TE_DIR}/Global.Helper.cpp"
    "${TE_DIR}/Global.Injector.cpp"
    "${TE_DIR}/Global.Librarian.cpp"
    "${TE_DIR}/Global.Mapping.cpp"
    "${TE_DIR}/Global.OEPFinder.cpp"
    "${TE_DIR}/Global.Realigner.cpp"
    "${TE_DIR}/Global.Threader.cpp"
    "${TE_DIR}/Global.TLS.cpp"
    "${TE_DIR}/stdafx.cpp"
    "${TE_DIR}/LzmaDec.cpp"
    "${TE_DIR}/TitanEngine.Breakpoints.cpp"
    "${TE_DIR}/TitanEngine.cpp"
    "${TE_DIR}/TitanEngine.Debugger.Context.cpp"
    "${TE_DIR}/TitanEngine.Debugger.Control.cpp"
    "${TE_DIR}/TitanEngine.Debugger.cpp"
    "${TE_DIR}/TitanEngine.Debugger.Data.cpp"
    "${TE_DIR}/TitanEngine.Debugger.DebugLoop.cpp"
    "${TE_DIR}/TitanEngine.Debugger.Helper.cpp"
    "${TE_DIR}/TitanEngine.Debugger.Memory.cpp"
    "${TE_DIR}/TitanEngine.Disassembler.cpp"
    "${TE_DIR}/TitanEngine.Dumper.cpp"
    "${TE_DIR}/TitanEngine.Engine.cpp"
    "${TE_DIR}/TitanEngine.Engine.Simplification.cpp"
    "${TE_DIR}/TitanEngine.Exporter.cpp"
    "${TE_DIR}/TitanEngine.Handler.cpp"
    "${TE_DIR}/TitanEngine.Hider.cpp"
    "${TE_DIR}/TitanEngine.Hooks.cpp"
    "${TE_DIR}/TitanEngine.Importer.cpp"
    "${TE_DIR}/TitanEngine.Injector.cpp"
    "${TE_DIR}/TitanEngine.Librarian.cpp"
    "${TE_DIR}/TitanEngine.OEPFinder.cpp"
    "${TE_DIR}/TitanEngine.PE.Convert.cpp"
    "${TE_DIR}/TitanEngine.PE.cpp"
    "${TE_DIR}/TitanEngine.PE.Data.cpp"
    "${TE_DIR}/TitanEngine.PE.Fixer.cpp"
    "${TE_DIR}/TitanEngine.PE.Overlay.cpp"
    "${TE_DIR}/TitanEngine.PE.Section.cpp"
    "${TE_DIR}/TitanEngine.Process.cpp"
    "${TE_DIR}/TitanEngine.Realigner.cpp"
    "${TE_DIR}/TitanEngine.Relocator.cpp"
    "${TE_DIR}/TitanEngine.Resourcer.cpp"
    "${TE_DIR}/TitanEngine.Static.cpp"
    "${TE_DIR}/TitanEngine.Threader.cpp"
    "${TE_DIR}/TitanEngine.TLS.cpp"
    "${TE_DIR}/TitanEngine.Tracer.cpp"
    "${TE_DIR}/TitanEngine.TranslateName.cpp"
    # Module-definition file: CMake passes /DEF: to the linker automatically
    "${TE_DIR}/TitanEngine.def"
    # Resource file (version info, icons)
    "${TE_DIR}/TitanEngine.rc"
)

# Make sure rc.exe can resolve LOGO.bmp / MAINICON.ico relative to the .rc file
set_source_files_properties("${TE_DIR}/TitanEngine.rc"
    PROPERTIES COMPILE_FLAGS "/I \"${TE_DIR}\""
)

# Public header available to consumers via find_package(TitanEngine)
target_include_directories(TitanEngine
    PRIVATE
        "${TE_DIR}"
        "${SCYLLA_DIR}"
    INTERFACE
        "$<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/SDK/C>"
        "$<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>"
)

# Architecture-specific Windows version macros (match original vcxproj)
if(CMAKE_SIZEOF_VOID_P EQUAL 8)
    target_compile_definitions(TitanEngine PRIVATE
        WINVER=0x0502 _WIN32_WINNT=0x0502 NTDDI_VERSION=0x05020000 _AMD64_ _WIN64
    )
else()
    target_compile_definitions(TitanEngine PRIVATE
        WINVER=0x0501 _WIN32_WINNT=0x0501 NTDDI_VERSION=0x05010000 WIN32
    )
endif()

target_compile_definitions(TitanEngine PRIVATE
    _WINDOWS _USRDLL UNPACKERENGINE_EXPORTS UNICODE _UNICODE
    $<$<CONFIG:Debug>:_DEBUG>
    $<$<NOT:$<CONFIG:Debug>>:NDEBUG>
)

# /Zc:threadSafeInit- matches the original project setting
target_compile_options(TitanEngine PRIVATE /W3 /Zc:threadSafeInit-)

target_link_libraries(TitanEngine PRIVATE
    scylla_wrapper
    "${TE_DIR}/distorm_${TITAN_ARCH_SUFFIX}.lib"
    "${TE_DIR}/ntdll_${TITAN_ARCH_SUFFIX}.lib"
    imagehlp
    psapi
)

# ── Install rules ─────────────────────────────────────────────────────────────
install(TARGETS TitanEngine
    EXPORT  TitanEngineTargets
    RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"          # TitanEngine.dll
    LIBRARY DESTINATION "${CMAKE_INSTALL_LIBDIR}"          # (not used on Windows)
    ARCHIVE DESTINATION "${CMAKE_INSTALL_LIBDIR}"          # TitanEngine.lib (import)
)

install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/SDK/C/TitanEngine.h"
    DESTINATION "${CMAKE_INSTALL_INCLUDEDIR}"
)

# ── CMake package-config files ────────────────────────────────────────────────
configure_package_config_file(
    "${CMAKE_CURRENT_SOURCE_DIR}/cmake/TitanEngineConfig.cmake.in"
    "${CMAKE_CURRENT_BINARY_DIR}/TitanEngineConfig.cmake"
    INSTALL_DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/TitanEngine"
)

write_basic_package_version_file(
    "${CMAKE_CURRENT_BINARY_DIR}/TitanEngineConfigVersion.cmake"
    VERSION     ${PROJECT_VERSION}
    COMPATIBILITY SameMajorVersion
)

install(EXPORT TitanEngineTargets
    FILE      TitanEngineTargets.cmake
    NAMESPACE TitanEngine::
    DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/TitanEngine"
)

install(FILES
    "${CMAKE_CURRENT_BINARY_DIR}/TitanEngineConfig.cmake"
    "${CMAKE_CURRENT_BINARY_DIR}/TitanEngineConfigVersion.cmake"
    DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/TitanEngine"
)
