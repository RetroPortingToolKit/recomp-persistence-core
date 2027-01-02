# The default build must not even look for the build computer's zlib.
file(REMOVE_RECURSE "${BINARY}")
file(WRITE "${BINARY}/modules/FindZLIB.cmake" "message(FATAL_ERROR \"looked for a system zlib\")\n")
function(configure build)
    execute_process(COMMAND "${CMAKE_COMMAND}" -S "${SOURCE}" -B "${BINARY}/${build}" -G "${GENERATOR}"
        "-DCMAKE_MAKE_PROGRAM=${MAKE}" "-DCMAKE_C_COMPILER=${C}" "-DCMAKE_CXX_COMPILER=${CXX}"
        "-DCMAKE_MODULE_PATH=${BINARY}/modules" -DBUILD_TESTING=OFF ${ARGN}
        RESULT_VARIABLE status OUTPUT_VARIABLE output ERROR_VARIABLE output)
    set(status "${status}" PARENT_SCOPE)
    set(output "${output}" PARENT_SCOPE)
endfunction()
configure(default)
if(NOT status EQUAL 0 OR NOT output MATCHES "zlib = bundled")
    message(FATAL_ERROR "The default build does not use the bundled zlib:\n${output}")
endif()
configure(auto -DRECOMP_PERSISTENCE_ZLIB=AUTO)
if(status EQUAL 0 OR NOT output MATCHES "looked for a system zlib")
    message(FATAL_ERROR "This test no longer sees a search for the system zlib:\n${output}")
endif()
