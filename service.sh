#!/system/bin/sh
# nocrashuploader late_start service stage
#
# If a daemon launched before post-fs-data, or an rc trigger issued an explicit start later in boot, stop it.

MODDIR=${0%/*}
TAG=nocrashuploader
LOGFILE="$MODDIR/module.log"
SERVICES="crashuploader crashreporterd crashtelemetry"

logline() {
    if command -v log >/dev/null 2>&1; then
        log -t "$TAG" "$*"
    fi
    echo "$(date '+%m-%d %H:%M:%S') $*" >> "$LOGFILE"
}

for SVC in $SERVICES; do
    before=$(getprop "init.svc.$SVC")
    stop "$SVC" 2>/dev/null
    case "$before" in
        running|restarting)
            logline "service: $SVC was RUNNING. Sop sent, state now: '$(getprop "init.svc.$SVC")'"
            ;;
        *)
            logline "service: $SVC not running (svc='$before'). Nothing to do here"
            ;;
    esac
done

# Background watchdog: only logs when it actually catches a resurrection.
(
    for d in 2 5 10 20 40 60 120; do
        sleep $d
        for SVC in $SERVICES; do
            state=$(getprop "init.svc.$SVC")
            case "$state" in
                running|restarting)
                    stop "$SVC" 2>/dev/null
                    logline "service(+${d}s): $SVC was '$state' again. Re-stopped (now '$(getprop "init.svc.$SVC")')"
                    ;;
            esac
        done
    done

    # Final report: service states + the uploader binary itself.
    summary=""
    for SVC in $SERVICES; do
        summary="$summary $SVC='$(getprop "init.svc.$SVC")'"
    done
    # The [o] bracket keeps pgrep from matching this very command line.
    final=$(pgrep -f "[o]vr_crashuploader64" | tr '\n' ' ')
    if [ -n "$final" ]; then
        logline "service: WARNING! uploader binary still running (pid: $final) after watchdog; a service name may have changed in a firmware update"
    else
        logline "service: watchdog finished —$summary"
    fi
) &

exit 0
