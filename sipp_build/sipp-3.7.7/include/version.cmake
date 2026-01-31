execute_process(
     COMMAND /usr/bin/git describe --tags --always --first-parent
     WORKING_DIRECTORY /workspace/Documents/DevOps/sipp/sipp_build/sipp-3.7.7
     OUTPUT_VARIABLE VERSION
     OUTPUT_STRIP_TRAILING_WHITESPACE
 )
 configure_file(${SRC} ${DST} @ONLY)
