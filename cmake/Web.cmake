set(DETHRACE_WEB_PORT 8000 CACHE STRING "Local port for run-web")
if(EMSCRIPTEN)
    set(web_dir "${CMAKE_BINARY_DIR}")
    set(shell "${CMAKE_SOURCE_DIR}/web/shell.html")
    # EXPECTED_HASH reuses an existing verified download, including offline builds.
    set(demo "${web_dir}/carmdemo.zip")
    file(DOWNLOAD "https://rr2000.cwaboard.co.uk/R4/PC/carmdemo.zip" "${demo}"
        HTTPHEADER "User-Agent: Dethrace/1.0"
        EXPECTED_HASH SHA256=b11f81f57fcd657f00af308e61dd5e5d601069a19b82c0262362773f389576b1
        TLS_VERIFY ON SHOW_PROGRESS)
    set(stamp "${web_dir}/demo.stamp")
    add_custom_command(OUTPUT "${stamp}"
        COMMAND "${CMAKE_COMMAND}" -E tar xf "${demo}" DATA
        COMMAND "${CMAKE_COMMAND}" -E touch "${stamp}"
        DEPENDS "${demo}"
        VERBATIM)
    add_custom_target(web-data DEPENDS "${stamp}")
    add_dependencies(dethrace web-data)
    set_target_properties(dethrace PROPERTIES SUFFIX ".html" RUNTIME_OUTPUT_DIRECTORY "${web_dir}/site")
    set_property(TARGET dethrace APPEND PROPERTY LINK_DEPENDS "${shell}" "${demo}")
    target_link_options(dethrace PRIVATE
        -sALLOW_MEMORY_GROWTH=1 -sINITIAL_MEMORY=134217728 -sSTACK_SIZE=8388608
        -sCASE_INSENSITIVE_FS=1 -sASYNCIFY=1 -sASYNCIFY_STACK_SIZE=131072
        -sEMULATE_FUNCTION_POINTER_CASTS=1 -lidbfs.js -sEXPORTED_RUNTIME_METHODS=callMain,FS,IDBFS
        "--shell-file=${shell}" "--preload-file=${web_dir}/DATA@/DATA"
        "--exclude-file=*.MID")
    add_custom_target(web DEPENDS dethrace)
else()
    set(web_dir "${CMAKE_BINARY_DIR}/web")
    add_custom_target(web
        COMMAND emcmake "${CMAKE_COMMAND}" -S "${CMAKE_SOURCE_DIR}" -B "${web_dir}" -DCMAKE_BUILD_TYPE=Release
        COMMAND "${CMAKE_COMMAND}" --build "${web_dir}" --target dethrace --parallel
        USES_TERMINAL VERBATIM)
endif()

add_custom_target(wasm DEPENDS web)
add_custom_target(run-web
    COMMAND "${CMAKE_COMMAND}" -E echo "Open http://localhost:${DETHRACE_WEB_PORT}/dethrace.html (Ctrl+C to stop)"
    COMMAND python3 -m http.server "${DETHRACE_WEB_PORT}" --bind 127.0.0.1 --directory "${web_dir}/site"
    DEPENDS web
    USES_TERMINAL VERBATIM)
