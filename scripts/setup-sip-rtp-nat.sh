#!/usr/bin/env bash
set -e

WIFI_IF="wlo1"
TAP_IF="tap0"
FREEPBX_IP="192.168.20.2"

# Enable IPv4 forwarding
sudo sysctl -w net.ipv4.ip_forward=1

# Forward SIP signaling (UDP 5060)
sudo iptables -t nat -C PREROUTING -i "$WIFI_IF" -p udp --dport 5060 -j DNAT --to-destination "${FREEPBX_IP}:5060" 2>/dev/null || \
  sudo iptables -t nat -A PREROUTING -i "$WIFI_IF" -p udp --dport 5060 -j DNAT --to-destination "${FREEPBX_IP}:5060"

sudo iptables -t nat -C POSTROUTING -o "$TAP_IF" -p udp -d "$FREEPBX_IP" --dport 5060 -j MASQUERADE 2>/dev/null || \
  sudo iptables -t nat -A POSTROUTING -o "$TAP_IF" -p udp -d "$FREEPBX_IP" --dport 5060 -j MASQUERADE

# Forward RTP audio media range (UDP 10000:20000)
sudo iptables -t nat -C PREROUTING -i "$WIFI_IF" -p udp --dport 10000:20000 -j DNAT --to-destination "${FREEPBX_IP}:10000-20000" 2>/dev/null || \
  sudo iptables -t nat -A PREROUTING -i "$WIFI_IF" -p udp --dport 10000:20000 -j DNAT --to-destination "${FREEPBX_IP}:10000-20000"

sudo iptables -t nat -C POSTROUTING -o "$TAP_IF" -p udp -d "$FREEPBX_IP" --dport 10000:20000 -j MASQUERADE 2>/dev/null || \
  sudo iptables -t nat -A POSTROUTING -o "$TAP_IF" -p udp -d "$FREEPBX_IP" --dport 10000:20000 -j MASQUERADE

# Allow RTP through UFW if active
if command -v ufw >/dev/null 2>&1; then
  sudo ufw allow 5060/udp || true
  sudo ufw allow 10000:20000/udp || true
fi

echo "SIP (5060/udp) and RTP (10000:20000/udp) forwarding configured for ${FREEPBX_IP}."
sudo iptables -t nat -L PREROUTING -n -v | grep -E "5060|10000:20000" || true
