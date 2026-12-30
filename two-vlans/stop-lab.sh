#!/bin/sh
# Lab 15: takes away the switch and the four computers. Run it with: sudo ./stop-lab.sh
# It only touches what start-lab.sh made, and it's fine to run it twice.
PATH=/usr/sbin:/usr/bin:/sbin:/bin

if [ "$(id -u)" -ne 0 ]; then
  echo "Run it as the administrator: sudo ./stop-lab.sh"
  exit 1
fi
for name in pc1 pc2 staff1 staff2; do
  if [ -e "/sys/class/net/port-$name" ]; then ip link delete "port-$name"; fi
  if [ -e "/run/netns/$name" ]; then ip netns delete "$name"; fi
done
if [ -e /sys/class/net/sw1 ]; then ip link delete sw1; fi
echo "The switch and the four computers are gone."
