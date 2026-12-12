#!/system/bin/sh
# G0335D: 本内核的 wlan.ko 卸载不掉（rmmod 失败），但 HAL 关闭 WiFi 时仍会把
# wlan.driver.status 置为 unloaded -> 下次 enable 时 HAL 再 insmod 得到 EEXIST
# -> "Failed to load WiFi driver" -> WiFi 再也打不开（只能重启）。
# 这里守护：只要内核里模块在，属性就保持 ok，HAL 就会跳过加载直接复用。
while :; do
  if grep -q '^wlan ' /proc/modules; then
    if [ "$(getprop wlan.driver.status)" != "ok" ]; then
      setprop wlan.driver.status ok
      echo "$(date) prop reset to ok" >> /data/local/tmp/wlan_keep.log
    fi
  fi
  sleep 3
done
