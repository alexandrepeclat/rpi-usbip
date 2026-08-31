#!/bin/bash
set -e

echo "=== 1. Install usbip ==="
apt update
apt install -y usbip

echo "=== 2. Load modules at boot ==="
cat > /etc/modules-load.d/usbip.conf << 'EOF'
usbip_core
usbip_host
EOF

echo "=== 3. Systemd service for usbipd ==="
cat > /etc/systemd/system/usbipd.service << 'EOF'
[Unit]
Description=USB/IP host daemon
After=network.target

[Service]
Type=forking
ExecStart=/usr/sbin/usbipd -D
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

echo "=== 4. Script for automatic binding any plugged USB device (via Udev rule) ==="
cat > /usr/local/bin/usbip-autobind.sh << 'EOF'
#!/bin/bash
BUSID="$1"
sleep 1
/usr/sbin/usbip bind -b "$BUSID"
EOF
chmod +x /usr/local/bin/usbip-autobind.sh

echo "=== 5. Udev rule calling the autobind script when an USB device is plugged ==="
cat > /etc/udev/rules.d/99-usbip.rules << 'EOF'
SUBSYSTEM=="usb", ACTION=="add", ENV{DEVTYPE}=="usb_device", ATTR{bDeviceClass}!="09", RUN+="/usr/local/bin/usbip-autobind.sh %k"
EOF

echo "=== 6. Apply changes ==="
systemctl daemon-reload
systemctl enable --now usbipd.service
udevadm control --reload-rules
udevadm trigger --subsystem-match=usb

echo "=== Done ==="
echo "Check with: systemctl status usbipd"
echo "Then:       usbip list -r localhost"