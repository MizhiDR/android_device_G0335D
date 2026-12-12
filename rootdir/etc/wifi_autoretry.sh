#!/system/bin/sh
# G0335D: 开机首次 setWifiEnabled 会因 wlan.ko 尚未就绪被框架判失败并关回 WiFi。
# boot 完成后按"保存的开关状态"重试使能（svc 走的 service call 通道，实测可用）。
LOG=/data/local/tmp/wifi_autoretry.log
echo "==== $(date) start" >> $LOG
i=0
while [ "$(getprop sys.boot_completed)" != "1" ]; do
  i=$((i+1)); [ $i -gt 180 ] && exit 1; sleep 1
done
sleep 10
i=0
while [ $i -lt 40 ]; do
  [ "$(settings get global wifi_on)" = "1" ] || exit 0
  st=$(dumpsys wifi 2>/dev/null | grep -m1 'Wi-Fi is')
  case "$st" in
    *"is enabled"*)
      if dumpsys wifi 2>/dev/null | grep -m1 'mNetworkInfo' | grep -q CONNECTED; then
        echo "$(date) connected (try=$i)" >> $LOG; exit 0
      fi
      ;;
    *)
      echo "$(date) try=$i enable" >> $LOG
      svc wifi enable
      ;;
  esac
  sleep 5
  i=$((i+1))
done
echo "$(date) end after $i tries" >> $LOG
exit 0
