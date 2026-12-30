# Lab 6: Shared, bridged or host-only: networks for a VM in Parallels

A VM in Parallels can be on three kinds of networks. Pick the wrong one, and your practice machine is on your real network. In this lab you try two of them,
and you find out when to use the third one. These are the commands and settings of the video.

Are you on Windows? Use [our VMware guide](../windows-vmware-workstation/README.md), steps 9 and 10. VMware calls "shared" **NAT**.

**What we tried ourselves:** the commands below on **shared** and on **host-only**, in a VM with Ubuntu 26.04.1 and Parallels Desktop 27.1.0, on December 29, 2026.
The outputs are from there. The clicks in Parallels' own windows follow
[Parallels' guide](https://docs.parallels.com/landing/pdfm-ug/parallels-desktop-for-mac-27-users-guide/parallels-desktop-preferences-and-virtual-machine-settings/virtual-machine-settings/hardware-settings/network-settings).
We did **not** try bridged, on purpose.

## What you need

- A Mac with **Parallels Desktop**. Use [Lab 3](../parallels-on-mac/README.md).
- One **Linux VM** in it, for example the Ubuntu from [Lab 4](../docker-on-ubuntu/README.md). A **virtual machine**, or VM, is a whole pretend computer that runs
  inside your real one.

You don't type in any addresses. Parallels hands them out.

## The three choices

| Network | Address starts with | Gets out? | Can others reach it? | Good for |
|---|---|---|---|---|
| **Shared**, what a new VM gets | `10.211.55` | Yes | No, unless you forward a port | Everyday use |
| **Bridged** | Typically an address from your router | Yes | Yes, everybody on your real network | A server you want to share |
| **Host-only** | `10.37.129` | No | Only your Mac and the other VMs on it | Lab machines |

On shared, the VM can also reach your Mac and your other VMs on shared. So it's hidden, but it isn't locked in. The addresses are the ones Parallels uses if nobody changed them.

## Step 1. Open the network settings

1. Start the VM.
2. At the top of your screen, click **Actions**, then **Configure**.
3. Go to **Hardware**, and then **Network**.

**It worked if** you see the menu **Source** with the three choices. Leave it on **Shared Network** for now.

## Step 2. Look at shared

Open a terminal **inside the VM**, and type:

```bash
ip -brief address
```

This is ours:

```
lo               UNKNOWN        127.0.0.1/8 ::1/128
enp0s5           UP             10.211.55.26/24 metric 1024 fdb2:2c26:f4e4:0:21c:42ff:fe5e:5383/64 fe80::21c:42ff:fe5e:5383/64
```

Skip `lo`, that's the computer talking to itself. **It worked if** the other line has an address that starts with `10.211.55`. The last number is probably a different one on yours.

Now check if there's a way out:

```bash
ip route
```

```
default via 10.211.55.1 dev enp0s5 proto dhcp src 10.211.55.26 metric 1024
10.211.55.0/24 dev enp0s5 proto kernel scope link src 10.211.55.26 metric 1024
10.211.55.1 dev enp0s5 proto dhcp scope link src 10.211.55.26 metric 1024
```

**It worked if** there's a line that starts with `default`. Everything that isn't on its own network goes that way, so that line is the door to the outside.

## Step 3. Change it to host-only

1. Go back to the menu **Source**, and choose **Host-Only Network**. While the VM is running, you get the same choices at the top of your screen, under **Devices**, **Network**.
2. Give it a few seconds, and type the same two commands in the VM again:

   ```bash
   ip -brief address
   ip route
   ```

This is ours now:

```
lo               UNKNOWN        127.0.0.1/8 ::1/128
enp0s5           UP             10.37.129.14/24 metric 1024 fe80::21c:42ff:fe5e:5383/64
```

```
10.37.129.0/24 dev enp0s5 proto kernel scope link src 10.37.129.14 metric 1024
10.37.129.1 dev enp0s5 proto dhcp scope link src 10.37.129.14 metric 1024
```

**It worked if** the address starts with `10.37.129`, and the line that starts with `default` is gone. This VM has no route to anything outside of `10.37.129`.

If yours has a `default` line that points at `10.37.129.1`, that's inside of Parallels, and it doesn't lead to the internet.

## When is bridged right?

When other devices have to reach the VM. Let's say you built a small website in there, and you want to open it on your phone. Parallels says that it
[can be unstable over Wi-Fi](https://kb.parallels.com/en/4948), so use a cable if you can. Only do it on a network that's yours.

- **Never put a lab machine with attack tools on a bridged network.** One wrong address, and you're scanning a printer at work.
- **Never put a practice machine that's full of holes on one either.** Everybody on that network can reach it.
- **Shared isn't good enough for those two.** The VM can still reach your local network and the internet. They go on host-only.

Only test computers that you own, or where you have permission in writing.

## One more setting for a lab machine

Host-only still has your Mac on it, so keep your Mac updated. Parallels can also share your Mac's folders with the VM, whatever network it's on. Open **Configure**, then
**Security**, and turn on the setting that
[isolates the VM from your Mac](https://docs.parallels.com/landing/pdfm-ug/parallels-desktop-for-mac-27-users-guide/parallels-desktop-preferences-and-virtual-machine-settings/virtual-machine-settings/security-settings).

## Clean up

There's nothing to clean up. Leave the VM on host-only. If it needs updates, switch it to shared, update it, and switch it back. A machine that's full of holes on purpose stays on host-only.

Check the address every time before you start any tool.

## If yours looks different

| What you see | What to do |
|---|---|
| The old address is still there | The VM probably hasn't asked for a new one yet. Restart it, and look again |
| There's no address at all on host-only | The part of Parallels that hands them out, DHCP, may be off. On our Mac it was. With the Pro or Business Edition, open Parallels' preferences, **Network**, **Host-Only**, and turn on **Enable IPv4 DHCP** and **Connect Mac to this network** |
| There are more addresses on the same line, with colons in them | Those are IPv6 addresses. You can skip them here |
