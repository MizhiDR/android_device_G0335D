#!/system/bin/sh
# G0335D 开机 WiFi 自动重连（[stageL]）
#
# 根因：wlan.ko 只能由 wifi@1.0-service 在 start() 里 finit_module（提前由 init 加载会让
# HAL 拿到 EEXIST，判成 "Failed to load WiFi driver" 直接起不来）。HAL 加载完模块约
# 37ms 后就去创建 STA iface，此时 hdd/adapter 尚未就绪 ->
#   "Failed to create STA iface" -> ClientMode failed -> 框架把 WiFi 关回 disabled，
# 之后不再自己重试。手动点一次必成，因为那时模块早已加载完。
#
# [stageL] 旧版从未生效：服务 seclabel 是 vendor_legacy_daemon，该域下 dumpsys/settings/svc
# 全被 SELinux 拒绝，日志里留下的是 "state=[] wifi_on=" 这种空字符串。现在服务改到
# shell 域（与 adb shell 同域，命令能力一致），本脚本的判据也改成不依赖 settings：
# 只看 wlan0 有没有 IPv4。
#
# 判据：`ip -4 addr show wlan0` 拿到 inet 才算成功（框架 CONNECTED 但拿不到 IP 的情况
# 对用户一样是"没网"，不能算成功）。

LOG=/data/local/tmp/wifi_autoretry.log
exec >>"$LOG" 2>&1

echo "==== $(date) start"

has_ip() {
  ip -4 addr show wlan0 2>/dev/null | grep -q 'inet '
}

wifi_state() {
  dumpsys wifi 2>/dev/null | grep -m1 'Wi-Fi is'
}

# 让框架首次 setWifiEnabled 的失败尝试先走完，避免我们和它抢 HAL。
sleep 20

i=0
while [ "$(getprop sys.boot_completed)" != "1" ]; do
  i=$((i+1))
  [ $i -gt 120 ] && { echo "$(date) boot_completed timeout"; exit 1; }
  sleep 1
done

# 域能力自检：在错误的 SELinux 域（如 vendor_legacy_daemon）下，dumpsys 对 system_server
# 的 binder 调用会被拦，输出为空。此时本脚本做什么都是空转，直接退出。
# 注意：连日志都写不进去时 exec >> $LOG 会直接失败让 shell 退出，同样是安全的。
if [ -z "$(wifi_state)" ]; then
  echo "$(date) dumpsys wifi 输出为空：当前进程访问不到 system_server，退出"
  exit 1
fi

if has_ip; then
  echo "$(date) already connected: $(ip -4 addr show wlan0 | grep -m1 'inet ')"
  exit 0
fi

try=0
while [ $try -lt 5 ]; do
  st=$(wifi_state)
  echo "$(date) try=$try state=[$st]"

  case "$st" in
    *enabled*) ;;
    *) echo "$(date) wifi disabled -> enable"; svc wifi enable ;;
  esac

  # 给一次完整的上行时间（扫描 + 关联 + DHCP）
  n=0
  while [ $n -lt 20 ]; do
    if has_ip; then
      echo "$(date) connected (try=$try): $(ip -4 addr show wlan0 | grep -m1 'inet ')"
      exit 0
    fi
    sleep 1
    n=$((n+1))
  done

  # 还在 enabled 但拿不到 IP：多半是 HAL 侧 adapter 没建起来，关开一次重建接口。
  echo "$(date) try=$try no ip after 20s -> toggle disable/enable"
  svc wifi disable
  sleep 4
  svc wifi enable
  sleep 4

  try=$((try+1))
done

echo "$(date) end after $try tries, still no ip"
exit 0
