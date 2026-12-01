#!/system/bin/sh
# nocrashuploader post-fs-data stage
#
# Stops the crashuploader, crashreporterd, and crashtelemetry services.
# post-fs-data runs before most services start: a service that is in the
# "stopped" state at this point is skipped by class_start and never launches.

MODDIR=${0%/*}
TAG=nocrashuploader
LOGFILE="$MODDIR/module.log"
SERVICES="crashuploader crashreporterd crashtelemetry"

logline() {
    if command -v log >/dev/null 2>&1; then
        log -t "$TAG" "$*"
    fi
    # Permanent local log in case the logcat ring buffer evicted the earliest boot lines.
    echo "$(date '+%m-%d %H:%M:%S') $*" >> "$LOGFILE"
}

: > "$LOGFILE" 2>/dev/null

for SVC in $SERVICES; do
    before=$(getprop "init.svc.$SVC")
    # stderr suppressed: init prints "Unable to stop service" if a name ever
    # changes in a firmware update (then edit SERVICES above).
    stop "$SVC" 2>/dev/null
    case "$before" in
        running|restarting)
            logline "post-fs-data: $SVC was RUNNING. Stop sent, state now: '$(getprop "init.svc.$SVC")'"
            ;;
        stopped)
            logline "post-fs-data: $SVC already stopped. Keeping it disabled."
            ;;
        *)
            logline "post-fs-data: $SVC had not started (svc='$before'). Marked stopped so class_start skips it."
            ;;
    esac
done

exit 0
