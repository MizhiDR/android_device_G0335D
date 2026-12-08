#!/system/bin/sh
# Camera stack self-heal for G0335D (Gree G3S, MSM8996, LineageOS 15.1).
#
# Why this exists
# ---------------
# After a warm reboot the PMIC never drops the camera rails, so the sensors keep
# their previous power state and come up without a power-on reset.  Enumeration
# then fails for one of the three sensors.  Two different symptoms follow, and
# they look unrelated to a casual observer:
#
#   1. mm-qcamera-daemon spins forever on
#          pselect6(51, [3 13 15 48 50]) = -1 EBADF
#      because it closes a fd in one thread and leaves it in another thread's
#      select set.  cpu 100%, 62 threads, camera-provider-2-4 crash loops every
#      ~19 s, CameraService reports 0 devices.
#
#   2. The stack looks perfectly healthy -- 3 devices, cam_socket2/3/4 all
#      present -- but one sensor's static metadata is empty:
#          android.sensor.info.pixelArraySize      [0 0]
#          android.sensor.info.activeArraySize     [0 0 0 0]
#          android.scaler.availableProcessedSizes  int32[0]
#      Snap then dies with "width must be positive" in
#      CaptureModule.setUpCameraOutputs().
#
# Killing the daemon from userspace does work: its death closes every camera
# device fd it holds, the kernel runs release(), regulator_disable() actually
# cuts the rails, and the sensor gets a real power-on reset.  The next daemon
# enumerates fine.
#
# The old probe ("does /data/misc/camera/cam_socket4 exist") only caught symptom
# 1 and silently passed symptom 2, so it is replaced by the metadata check
# below.  The failure also moves between cameras from one restart to the next
# (device 2 empty -> restart -> device 0 empty), so a single retry is not
# enough: we allow up to three.

LOG=/data/local/tmp/cam_selfheal.log
SOCKDIR=/data/misc/camera

exec >>$LOG 2>&1
echo "=== $(date) camselfheal start ==="

# Give cameraserver / provider time to publish media.camera after boot_completed.
sleep 10

count_bad() {
	dumpsys media.camera 2>/dev/null | grep -A1 pixelArraySize | grep -c '0 0 \]'
}

count_devs() {
	dumpsys media.camera 2>/dev/null | grep -c 'Number of normal camera devices: 3'
}

restart_stack() {
	setprop ctl.stop cameraserver
	setprop ctl.stop camera-provider-2-4
	setprop ctl.stop qcamerasvr
	sleep 3
	rm -f $SOCKDIR/cam_socket0 $SOCKDIR/cam_socket1 $SOCKDIR/cam_socket2 \
	      $SOCKDIR/cam_socket3 $SOCKDIR/cam_socket4
	setprop ctl.start qcamerasvr
	sleep 3
	setprop ctl.start camera-provider-2-4
	setprop ctl.start cameraserver
	sleep 8
}

i=0
while [ $i -lt 3 ]; do
	bad=$(count_bad)
	devs=$(count_devs)
	echo "round $i: emptyPixelArray=$bad dev3=$devs"
	if [ "$bad" = "0" ] && [ "$devs" = "1" ]; then
		echo "healthy, nothing to do"
		exit 0
	fi
	restart_stack
	i=$((i + 1))
done

bad=$(count_bad)
devs=$(count_devs)
echo "after 3 rounds: emptyPixelArray=$bad dev3=$devs"
ls -l $SOCKDIR
if [ "$bad" != "0" ]; then
	# Still empty after three restarts: the rails are in a state only a real
	# power cycle clears.  Leave a loud marker so it is obvious what happened.
	echo "STILL BROKEN - needs a full power cycle (hold power 10s)"
fi
exit 0
