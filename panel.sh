#!/bin/bash
# DRAGON Panel SSH - Main menu (bilingual fa/en)
LANG_FILE=/etc/dragon-panel/lang
[ -f "$LANG_FILE" ] || echo "fa" > "$LANG_FILE"
L=$(cat "$LANG_FILE" 2>/dev/null || echo fa)

t() {
  # t "fa text" "en text"
  if [ "$L" = "en" ]; then echo "$2"; else echo "$1"; fi
}

header() {
  clear
  echo "===================================================="
  echo "         $(t 'پنل DRAGON SSH' 'DRAGON SSH Panel')"
  echo "===================================================="
}

pause() { read -rp "$(t 'Enter برای ادامه...' 'Press Enter to continue...')" _; }

set_lang() {
  echo "1) فارسی"; echo "2) English"
  read -rp "Choice: " c
  case "$c" in
    1) echo fa > "$LANG_FILE"; L=fa ;;
    2) echo en > "$LANG_FILE"; L=en ;;
  esac
}

create_user() {
  read -rp "$(t 'نام کاربری: ' 'Username: ')" u
  read -rsp "$(t 'رمز عبور: ' 'Password: ')" p; echo
  read -rp "$(t 'تاریخ انقضا (YYYY-MM-DD یا 0=بدون): ' 'Expiry (YYYY-MM-DD or 0=none): ')" exp
  read -rp "$(t 'محدودیت اتصال همزمان (0=نامحدود): ' 'Max concurrent (0=unlimited): ')" lim
  read -rp "$(t 'سهمیه ترافیک GB (0=نامحدود): ' 'Traffic quota GB (0=unlimited): ')" q
  useradd -m -s /bin/bash "$u" 2>/dev/null || { echo "$(t 'کاربر وجود دارد' 'User exists')"; return; }
  echo "$u:$p" | chpasswd
  # expiry
  if [ "$exp" != "0" ] && [ -n "$exp" ]; then
    chage -E "$exp" "$u" 2>/dev/null || true
  fi
  echo "MaxSessions $lim" > /etc/ssh/sshd_config.d/99-$u.conf 2>/dev/null || true
  echo "$(t 'کاربر ساخته شد' 'User created'): $u"
  echo "$u $exp $lim $q" >> /var/lib/dragon-panel/users.db
}

delete_user() {
  read -rp "$(t 'نام کاربری: ' 'Username: ')" u
  userdel -r "$u" 2>/dev/null && echo "$(t 'حذف شد' 'Deleted'): $u" || echo "$(t 'خطا' 'Error')"
  rm -f /etc/ssh/sshd_config.d/99-$u.conf
  sed -i "/^$u /d" /var/lib/dragon-panel/users.db 2>/dev/null
}

change_pass() {
  read -rp "$(t 'نام کاربری: ' 'Username: ')" u
  read -rsp "$(t 'رمز جدید: ' 'New password: ')" p; echo
  echo "$u:$p" | chpasswd && echo "$(t 'انجام شد' 'Done')"
}

list_users() {
  echo "----------------------------------------------------"
  printf "%-15s %-12s %-8s %-8s\n" "$(t 'کاربر' 'User')" "$(t 'انقضا' 'Expiry')" "$(t 'اتصال' 'Conn')" "$(t 'GB' 'GB')"
  echo "----------------------------------------------------"
  while read -r u exp lim q; do
    [ -z "$u" ] && continue
    printf "%-15s %-12s %-8s %-8s\n" "$u" "$exp" "$lim" "$q"
  done < /var/lib/dragon-panel/users.db 2>/dev/null
}

restart_services() {
  systemctl restart ssh 2>/dev/null || service ssh restart 2>/dev/null || true
  systemctl restart cron 2>/dev/null || service cron restart 2>/dev/null || true
  echo "$(t 'سرویس‌ها راه‌اندازی شدند' 'Services restarted')"
}

backup() {
  tar -czf /root/dragon-backup-$(date +%F).tar.gz /var/lib/dragon-panel /etc/dragon-panel 2>/dev/null
  echo "$(t 'بکاپ ساخته شد: /root/dragon-backup-*.tar.gz' 'Backup created: /root/dragon-backup-*.tar.gz')"
}

traffic_report() {
  echo "$(t 'گزارش ترافیک (iptables):' 'Traffic report (iptables):')"
  iptables -t mangle -L -v -x -n 2>/dev/null | head -40 || echo "$(t 'iptables در دسترس نیست' 'iptables unavailable')"
}

main_menu() {
  while true; do
    header
    echo "1) $(t 'ساخت کاربر' 'Create user')"
    echo "2) $(t 'حذف کاربر' 'Delete user')"
    echo "3) $(t 'تغییر رمز' 'Change password')"
    echo "4) $(t 'لیست کاربران' 'List users')"
    echo "5) $(t 'راه‌اندازی مجدد سرویس‌ها' 'Restart services')"
    echo "6) $(t 'گزارش ترافیک' 'Traffic report')"
    echo "7) $(t 'بکاپ' 'Backup')"
    echo "8) $(t 'تغییر زبان' 'Change language')"
    echo "0) $(t 'خروج' 'Exit')"
    read -rp "$(t 'انتخاب: ' 'Choice: ')" c
    case "$c" in
      1) create_user; pause ;;
      2) delete_user; pause ;;
      3) change_pass; pause ;;
      4) list_users; pause ;;
      5) restart_services; pause ;;
      6) traffic_report; pause ;;
      7) backup; pause ;;
      8) set_lang ;;
      0) exit 0 ;;
      *) echo "$(t 'نامعتبر' 'Invalid')" ; sleep 1 ;;
    esac
  done
}

main_menu