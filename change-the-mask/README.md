# Lab 13: Set IP addresses by hand, then break them

You give two computers their addresses by hand, you break the connection on purpose, and you fix it by changing only the mask. These are the
commands, settings and links of the video. There are two ways to do it:

- **With two Kali Linux VMs**, as in the video. Start with [step 1](#step-1-copy-the-vm).
- **With two containers**, if your computer has only 8 GB of memory. Go to [the small version](#the-small-version-two-containers).

**What we tried ourselves:** every command below in two Kali Linux VMs, in Parallels Desktop 27.1.0 on a Mac with Apple silicon, on December 30, 2026, and the small version with
Docker Desktop on the same Mac and the same day. The clicks in steps 1 and 2 come from the makers' pages, and we did **not** try them: we made the copy with a command.
We also didn't try any of it on a Windows computer.

## What you need

- A **Kali Linux VM**. On a Mac, use [Lab 9](../kali-on-mac/README.md). On Windows, use [our VMware guide](../windows-vmware-workstation/README.md), steps 1 to 8.
- Enough memory and disk space for two of them at the same time.

A **virtual machine**, or VM, is a pretend computer inside your real one.

| Computer | Test one | Test two | Test three |
|---|---|---|---|
| **first** | `10.77.0.10/24` | `10.77.0.10/24` | `10.77.0.10/16` |
| **second** | `10.77.0.20/24` | `10.77.1.20/24` | `10.77.1.20/16` |

The number after the slash is the **mask**. It says how much of the address is the network.

## Step 1. Copy the VM

Shut Kali down first. You want a **full clone**, so the copy stands on its own, and call it `second`.

| Program | What to click |
|---|---|
| [VirtualBox](https://docs.oracle.com/en/virtualization/virtualbox/7.2/user/working-with-vms.html) | Right-click the VM and choose **Clone**. For **MAC Address Policy**, choose the one that generates new addresses for all network adapters. Then choose **Full Clone**. You don't see that choice? Switch from **Basic** to **Expert** |
| [VMware Fusion Pro](https://techdocs.broadcom.com/us/en/vmware-cis/desktop-hypervisors/fusion-pro/26H2/using-vmware-fusion/creating-virtual-machines/cloning-virtual-machines-fusion-pro/clone-a-virtual-machine-fusion-pro.html) | **Virtual Machine**, **Create Full Clone** |
| [VMware Workstation Pro](https://techdocs.broadcom.com/us/en/vmware-cis/desktop-hypervisors/workstation-pro/26H2/using-vmware-workstation-pro/creating-virtual-machines-in-workstation-user-guide/cloning-virtual-machines.html) | **VM**, **Manage**, **Clone**, and choose the full clone |
| [Parallels Desktop](https://docs.parallels.com/landing/pdfm-ug/parallels-desktop-for-mac-27-users-guide/advanced-topics/working-with-virtual-machines/cloning-a-virtual-machine) | In Control Center, select the VM, and then **File**, **Clone** |

**The copy needs its own MAC address.** That's the hardware address of its network card. If two computers on one network have the same one, the traffic doesn't know where to go.
VMware makes a new one by itself. In Parallels, open the copy's settings, **Hardware**, **Network**, and click
[**Generate**](https://docs.parallels.com/landing/pdfm-ug/parallels-desktop-for-mac-27-users-guide/parallels-desktop-preferences-and-virtual-machine-settings/virtual-machine-settings/hardware-settings/network-settings).

**It worked if** you see two VMs in the list.

## Step 2. Put both on a private network

Open the network settings of **each** VM and change it to **host-only**. In Fusion, that one is called **Private to my Mac**.

Host-only means that the two can talk to each other and to your computer, and to nobody else. So if you type a wrong address in here, you can't bother anybody.

## Step 3. Take over the network card

Start both VMs and open a terminal in each. Kali has a program that manages the network for you, and today it would get in the way. Type this in **both**:

```bash
sudo nmcli device set eth0 managed no
sudo ip address flush dev eth0
```

- `sudo` runs a command as the administrator, and it asks for your password. Nothing shows while you type it. That's normal.
- `eth0` is the name of the network card.
- `flush` clears out the old address.

**It worked if** both commands say nothing. Kali may show you a message that the network connection has been disconnected. That's normal too.

## Step 4. Test one: the same network

On **first**:

```bash
sudo ip address add 10.77.0.10/24 dev eth0
```

On **second**:

```bash
sudo ip address add 10.77.0.20/24 dev eth0
```

Now ask from **first** if the other one is there:

```bash
ping -c 2 10.77.0.20
```

**It worked if** the end says `2 packets transmitted, 2 received, 0% packet loss`.

`/24` says that the first three numbers are the network. Both have `10.77.0`, so they're on the same network.

## Step 5. Test two: break it

You change just one number. On **second**:

```bash
sudo ip address flush dev eth0
sudo ip address add 10.77.1.20/24 dev eth0
```

On **first**, ping the new address:

```bash
ping -c 2 10.77.1.20
```

**It worked if** it doesn't work, and you see this:

```
ping: connect: Network is unreachable
```

The first computer compares three numbers. It has `10.77.0` on its side and `10.77.1` on the other, so that's a different network. To get there you need a router, and it doesn't have one.
So it doesn't even send the packet.

- **Unreachable** means that your own computer looked at the address and doesn't know how to get there.
- **No answer** means that the packet went out, and nothing came back.

## Step 6. Test three: move the line

You keep both addresses and change only the mask. On **first**:

```bash
sudo ip address flush dev eth0
sudo ip address add 10.77.0.10/16 dev eth0
```

On **second**:

```bash
sudo ip address flush dev eth0
sudo ip address add 10.77.1.20/16 dev eth0
```

On **first**, ping one more time:

```bash
ping -c 2 10.77.1.20
```

**It worked if** you get two replies again. `/16` says that only the first two numbers are the network. That's `10.77` on both sides, so they're neighbors again.

The address alone doesn't tell you who your neighbors are. The address and the mask together do.

## Clean up

1. Shut both VMs down. The addresses you typed are gone after a restart, so there's nothing to undo.
2. Delete the copy if you don't need it.
3. Set the network of your Kali back to what it was.

## The small version: two containers

A container is a lighter kind of box for running programs. You need **Docker Desktop**, installed and running: [on Windows](../windows-docker/README.md), [on a Mac](../docker-on-mac/README.md).

1. Open <https://github.com/marbendill/Network-Security>, click the green **Code** button, and then **Download ZIP**.
2. Unzip it. On a Mac, double-click the file. On Windows, right-click it, choose **Extract All...**, and click **Extract**.
3. Open a terminal and go to the lab's folder. That's Terminal on a Mac, and PowerShell on Windows.

   On a Mac:

   ```bash
   cd ~/Downloads/Network-Security-main/change-the-mask
   ```

   On Windows:

   ```powershell
   cd "$HOME\Downloads\Network-Security-main\Network-Security-main\change-the-mask"
   ```

4. Start both computers:

   ```
   docker compose up -d
   ```

   The first time, Docker makes the two computers, and that can take a few minutes. **It worked if** you see **Started** for `first` and `second`.
5. Go inside the first one:

   ```
   docker compose exec first bash
   ```

6. Open a second terminal, go to the same folder, and go inside the second one:

   ```
   docker compose exec second bash
   ```

**It worked if** one window starts with `root@first` and the other one with `root@second`.

Now do steps 3 to 6 from above, with two differences: **leave out the line with `nmcli`, and leave out the word `sudo`**. You're the administrator in there already. So the first command is:

```
ip address flush dev eth0
```

To clean up, type `exit` in both windows, and then:

```
docker compose down
```

To remove the lab's image too, use `docker compose down --rmi all`.

## If yours looks different

| What you see | What to do |
|---|---|
| `Cannot find device "eth0"`, or `Device "eth0" does not exist.` | Your network card has a different name. Type `ip address`, find the one that isn't `lo`, and use that name instead of `eth0` |
| The first ping gets no answer at all | Look at the network settings of both VMs again. A lot of times, one is on host-only and the other one isn't |
| `sudo: command not found`, in a container | Leave out the word `sudo` in there |
| `Address already assigned` | That address is on the card already. Run the line with `flush` first |
| `Cannot connect to the Docker daemon`, or `failed to connect to the docker API` | Docker Desktop isn't running. Open it, give it a minute, and try again |
| `no configuration file provided: not found` | You're in the wrong folder. Go to the folder that has `compose.yaml` in it |

Only use these addresses in a lab like this one, not on a network at work or at school.
