# NoCrashUploader (Meta Quest) by sheep

Stops crash report daemons crashuploader, crashreporterd, and
crashtelemetry.

When telemetry endpoints are unreachable because a system app like
com.oculus.bugreportuploader was disabled or blocked by a firewall,
the crashuploader daemon retries to upload failed crash-reports
15 times a second. This caused high CPU usage and prevents idling.

Stopping these daemons should reduce telemetry reporting and lower
CPU usage.

`post-fs-data.sh` stops crash uploader before the service classes start.
A stopped service is skipped by `class_start`, so it never launches.
If the daemon was started before post-fs-data or if something started
the daemon anyway, `service.sh` stops it again and watches it for
~4 minutes of uptime against late explicit `start` triggers.

Every action is written to logcat with the tag `nocrashuploader`. Check
the log with `adb logcat -d -s nocrashuploader`.

If the crash uploader was stopped successfully,
`adb shell su -c 'pgrep -f "[o]vr_crashuploader"'` must print nothing, and
`adb shell su -c 'getprop init.svc.crashuploader'` must print "stopped".

In case of errors, check if the daemon was renamed e.g. after an OS
update. The correct name can be found by running
`adb shell su -c 'getprop | grep init.svc | grep -i crash'`
`adb shell su -c 'grep -r crashuploader /product/etc/init'`
Edit the name of `varSVC=` accordingly in `post-fs-data.sh` and
`service.sh` in `/data/adb/modules/nocrashuploader`.
