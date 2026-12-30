# Lab 15: Split one switch into two VLANs on Kali Linux

You have one switch with two groups of people on it, and you split it in two, so the groups can't reach each other. These are the files and commands of the video.

**What we tried ourselves:** every command from step 1 to the cleanup, in a Kali Linux VM in Parallels Desktop 27.1.0 on a Mac with Apple silicon, on December 30, 2026. We put the files into the VM
another way, so the download below is the one part we didn't try in Kali. We did **not** try it in a VM on Windows or on an Intel Mac.

## What you need

- A **Kali Linux VM**, a whole computer that runs inside your real one. On a Mac, use [Lab 9](../kali-on-mac/README.md). On Windows, use
  [our VMware guide](../windows-vmware-workstation/README.md), steps 1 to 8.
- Internet in the VM for the download. After that, the lab runs without it.

**Do all of this inside Kali, not on your real computer.** The lab isn't for Docker.

Everything here is made out of software, on one switch called `sw1`:

| Computer | Address | Port on the switch | VLAN you give it |
|---|---|---|---|
| `pc1`, a gaming computer | `10.50.0.200` | `port-pc1` | 30 |
| `pc2`, a gaming computer | `10.50.0.201` | `port-pc2` | 30 |
| `staff1`, a staff computer | `10.50.0.140` | `port-staff1` | 20 |
| `staff2`, a staff computer | `10.50.0.141` | `port-staff2` | 20 |

A **VLAN**, a virtual local area network, makes one switch act like several separate ones. Every VLAN has a number.

## Get the files

1. In Kali, open the browser and go to <https://github.com/marbendill/Network-Security>. Click the green **Code** button, and then **Download ZIP**.
   Is your VM on host-only from another lab? Then it has no internet. Switch it to the shared network (NAT) for the download, and back again afterwards.
2. Open the folder **Downloads**, right-click the file, and extract it there.
3. Open a terminal and go to the lab's folder:

   ```bash
   cd ~/Downloads/Network-Security-main/two-vlans
   ```

4. Type `ls` to list the files.

**It worked if** you see `start-lab.sh` and `stop-lab.sh`. In the video, the folder has a shorter path.

## Step 1. Start the lab

```bash
sudo ./start-lab.sh
```

`sudo` runs it as the administrator, so it asks for your password. Nothing shows while you type it. That's normal.

**It worked if** you see this:

```
Switch    sw1
Computer  pc1     10.50.0.200  on port-pc1
Computer  pc2     10.50.0.201  on port-pc2
Computer  staff1  10.50.0.140  on port-staff1
Computer  staff2  10.50.0.141  on port-staff2
```

Each computer is a **network namespace**, a part of Linux that has its own network, separate from everything else.

## Step 2. Everybody can reach everybody

`sudo ip netns exec pc1` means: run this inside `pc1`. So here, `pc1` asks `pc2` twice, are you there?

```bash
sudo ip netns exec pc1 ping -c 2 10.50.0.201
```

**It worked if** the end says `2 packets transmitted, 2 received, 0% packet loss`. Press the up arrow, change the end, and try the others:

```bash
sudo ip netns exec pc1 ping -c 2 10.50.0.140
sudo ip netns exec pc1 ping -c 2 10.50.0.141
sudo ip netns exec pc2 ping -c 2 10.50.0.140
sudo ip netns exec pc2 ping -c 2 10.50.0.141
sudo ip netns exec staff1 ping -c 2 10.50.0.141
```

**It worked if** everybody answers. So a player at `pc1` is on the same network as the staff.

## Step 3. Turn VLANs on

```bash
sudo ip link set sw1 type bridge vlan_filtering 1
```

Linux calls a software switch a **bridge**, and the `1` means on. If it worked, it says nothing. That goes for all the commands in step 4 too.

## Step 4. Put each port in its VLAN

It's two commands for each port. The first one puts the port in its new VLAN, and the second one takes it out of VLAN 1, where every port on this switch starts. Use the up arrow, so you only have to change the name
and the number.

The gaming side is VLAN 30:

```bash
sudo bridge vlan add dev port-pc1 vid 30 pvid untagged
sudo bridge vlan del dev port-pc1 vid 1
sudo bridge vlan add dev port-pc2 vid 30 pvid untagged
sudo bridge vlan del dev port-pc2 vid 1
```

The staff side is VLAN 20:

```bash
sudo bridge vlan add dev port-staff1 vid 20 pvid untagged
sudo bridge vlan del dev port-staff1 vid 1
sudo bridge vlan add dev port-staff2 vid 20 pvid untagged
sudo bridge vlan del dev port-staff2 vid 1
```

- `vid` is the number of the VLAN.
- `pvid` means that whatever comes in from that computer goes into this VLAN.
- `untagged` means that frames go out to the computer the normal way, with no VLAN label on them.

## Step 5. Look at the table

```bash
sudo bridge vlan show
```

**It worked if** you see this:

```
port              vlan-id
sw1               1 PVID Egress Untagged
port-pc1          30 PVID Egress Untagged
port-pc2          30 PVID Egress Untagged
port-staff1       20 PVID Egress Untagged
port-staff2       20 PVID Egress Untagged
```

The line for `sw1` itself still says 1. That's fine, because you didn't plug anybody into it.

## Step 6. Test both sides

Inside each group, nothing changed. These two still work:

```bash
sudo ip netns exec pc1 ping -c 2 10.50.0.201
sudo ip netns exec staff1 ping -c 2 10.50.0.141
```

Now try a staff computer from a gaming computer:

```bash
sudo ip netns exec pc1 ping -c 2 10.50.0.140
```

**It worked if** there isn't one reply, and the end says `0 received` and `100% packet loss`. You may also see `Destination Host Unreachable`, with `10.50.0.200` in front of it. That's `pc1` itself, telling you it
couldn't find anybody.

It's the same switch and the same address. But the switch only sends the frames of `pc1` to ports in VLAN 30, so the staff computers never hear the question.

In a real building, you'd also give each VLAN its own address range. If the two sides need to talk, you put a router between them, and you decide what gets through.

## Clean up

```bash
sudo ./stop-lab.sh
```

**It worked if** it says `The switch and the four computers are gone.` Your Kali is back the way it was.

## If yours looks different

| What you see | What to do |
|---|---|
| `command not found` or `Permission denied` for `./start-lab.sh` | The files lost their permission to run. Type `chmod +x start-lab.sh stop-lab.sh` and try again |
| `The lab is already running` | Run `sudo ./stop-lab.sh`, and then start it again |
| `staff1` still answers at the end | VLAN filtering is probably off. Run the command from step 3 again |
| `pc1` can't reach `pc2` at the end | Look at the table. One of those two ports probably doesn't have its 30. Run the `add` command for that port again, and check the spelling of its name |
| Already the first pings in step 2 fail | Do you have Docker or a firewall in the same Kali? That can block the traffic on the switch. `start-lab.sh` prints a note if it finds that. Use a Kali without it |
| There are more ports in your table | They belong to something else on your machine, for example Docker. Skip them |

These commands are only for this lab. On a switch at work or at school, ask the person who runs it first.
