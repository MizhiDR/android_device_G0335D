#!/system/bin/sh
# G0335D: pm-service 投票链路（8.1 libperipheral_client ABI）不可用，
# 由 init 直接 hold /dev/subsys_modem -> PIL 上电 modem 并保持。
# 必须等 /firmware（by-name/modem，vfat）挂载好，否则 PIL 找不到 modem 固件。
LOG=/data/local/tmp/modem_hold.log
echo "==== $(date) start" > $LOG
i=0
while ! grep -q ' /firmware ' /proc/mounts; do
  i=$((i+1)); [ $i -gt 120 ] && { echo "timeout waiting /firmware" >> $LOG; exit 1; }
  sleep 1
done
i=0
while [ ! -c /dev/subsys_modem ]; do
  i=$((i+1)); [ $i -gt 60 ] && { echo "timeout waiting /dev/subsys_modem" >> $LOG; exit 1; }
  sleep 1
done
sleep 1
exec 3</dev/subsys_modem || { echo "open failed" >> $LOG; exit 1; }
echo "$(date) modem hold acquired" >> $LOG
while :; do sleep 3600; done
