#!/bin/bash
# DRAGON Panel SSH - Installer (Ubuntu 22.04)
set -e

if [ "$(id -u)" -ne 0 ]; then
  echo "Run as root: sudo bash install.sh"
  exit 1
fi

apt-get update -y >/dev/null 2>&1
apt-get install -y curl wget jq python3 sqlite3 openssh-server cron >/dev/null 2>&1

mkdir -p /etc/dragon-panel /var/lib/dragon-panel /opt/dragon-panel
cp -r "$(dirname "$0")"/* /opt/dragon-panel/ 2>/dev/null || true

# default language: bilingual prompt
if [ ! -f /etc/dragon-panel/lang ]; then
  echo "fa" > /etc/dragon-panel/lang
fi

# install main entry
cat > /usr/local/bin/dragon-panel <<'EOF'
#!/bin/bash
exec /opt/dragon-panel/panel.sh "$@"
EOF
chmod +x /usr/local/bin/dragon-panel /opt/dragon-panel/panel.sh

# ssh hardening (keep password auth enabled)
if grep -q "^#*PermitRootLogin" /etc/ssh/sshd_config; then
  sed -i 's/^#*PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config
else
  echo "PermitRootLogin yes" >> /etc/ssh/sshd_config
fi
if grep -q "^#*PasswordAuthentication" /etc/ssh/sshd_config; then
  sed -i 's/^#*PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config
else
  echo "PasswordAuthentication yes" >> /etc/ssh/sshd_config
fi
systemctl restart ssh 2>/dev/null || service ssh restart 2>/dev/null || true

echo "Installed. Run: dragon-panel"
EOF
chmod +x /workspace/app/install.sh