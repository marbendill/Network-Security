#!/bin/sh
# Lab 15: one switch and four computers, made out of software. Run it with: sudo ./start-lab.sh
# The switch sw1 is a Linux bridge. Each computer is a network namespace with one cable to its own port on the switch.
# Nothing here has a way out: the switch has no address of its own and no real network card in it.
set -eu
PATH=/usr/sbin:/usr/bin:/sbin:/bin

if [ "$(id -u)" -ne 0 ]; then
  echo "Run it as the administrator: sudo ./start-lab.sh"
  exit 1
fi
if [ -e /sys/class/net/sw1 ]; then
  echo "The lab is already running. To start fresh, run sudo ./stop-lab.sh first."
  exit 1
fi
for name in pc1 pc2 staff1 staff2; do
  if [ -e "/run/netns/$name" ] || [ -e "/sys/class/net/port-$name" ]; then
    echo "There's already something called $name here. Run sudo ./stop-lab.sh first."
    exit 1
  fi
done

# If a step fails, take away what's there already.
trap 'echo "That did not work, so I am taking the lab away again."; "$(dirname "$0")/stop-lab.sh"' EXIT

# The switch: VLANs are off, and every port starts out in VLAN 1.
ip link add sw1 type bridge vlan_filtering 0 vlan_default_pvid 1
ip link set sw1 up
echo "Switch    sw1"

computer() { # name, address
  ip netns add "$1"
  ip link add "port-$1" type veth peer name eth0 netns "$1"
  ip link set "port-$1" master sw1 up
  ip -n "$1" address add "$2/24" dev eth0
  ip -n "$1" link set lo up
  ip -n "$1" link set eth0 addrgenmode none up  # no IPv6 address: this lab only uses IPv4
  printf 'Computer  %-7s %-12s on port-%s\n' "$1" "$2" "$1"
}
computer pc1 10.50.0.200
computer pc2 10.50.0.201
computer staff1 10.50.0.140
computer staff2 10.50.0.141
trap - EXIT

# With Docker or a firewall on the same machine, Linux may filter what goes through the switch.
if [ "$(cat /proc/sys/net/bridge/bridge-nf-call-iptables 2>/dev/null || echo 0)" = 1 ]; then
  echo "Note: a firewall on this machine also checks what goes through sw1. If the first pings fail, that's probably why."
fi
