# nocrashuploader installer script

ui_print "******************************"
ui_print "   NoCrashUploader (Quest)"
ui_print "******************************"
ui_print ""
ui_print " Stops crash uploader and"
ui_print " telemetry services."
ui_print ""
ui_print " Fixes high idle CPU / battery"
ui_print " drain caused by upload retry"
ui_print " loop when bug report system"
ui_print " apps are blocked."
ui_print ""
ui_print " Does not write to system"
ui_print " partitions."
ui_print ""

set_perm "$MODPATH/post-fs-data.sh" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
