#!/bin/bash
set -e
sudo ip link set tap0 up
sudo ip addr add 192.168.30.13/24 dev tap0 2>/dev/null || true
sudo ip route replace 192.168.20.0/24 via 192.168.30.1 dev tap0
ip -br addr show tap0
ping -c 3 192.168.20.2
