# Lab 12: Watch ARP happen in Wireshark

You catch a computer asking for an address. You see the question, you see the answer, and then you see why it doesn't have to ask twice. These are
the files and commands of the video, and they're the same on Windows and on a Mac.

**What we tried ourselves:** every `docker` command below, with Docker Desktop on a Mac, on December 30, 2026. The version for Intel and AMD
processors builds and its programs start. We did **not** try it on a Windows computer.

## What you need

- **Docker Desktop**, installed and running. On Windows, use [our Docker guide](../windows-docker/README.md). On a Mac, use [Lab 1](../docker-on-mac/README.md).
- **Wireshark**, from <https://www.wireshark.org/download.html>.
- Internet for the first start. After that, the lab runs without it.

**Only record traffic on a network that you own, or where you have permission in writing.** This lab is yours, so here you're fine.

| Computer | IP address | MAC address |
|---|---|---|
| `scanner` | `10.10.1.10` | `02:00:0a:0a:01:0a` |
| `boxoffice` | `10.10.1.20` | `02:00:0a:0a:01:14` |
| `printer` | `10.10.1.30` | `02:00:0a:0a:01:1e` |
| `web` | `10.10.1.40` | `02:00:0a:0a:01:28` |

- The **IP address** is the one you type.
- The **MAC address** is the hardware address of the network card. You need it to deliver anything on the local network.
- **ARP**, the Address Resolution Protocol, finds the MAC address that goes with an IP address. That's what you're going to catch.

Docker takes `10.10.1.1` for itself.

## Get the files

1. Open <https://github.com/marbendill/Network-Security>, click the green **Code** button, and then **Download ZIP**.
2. Unzip it. On a Mac, double-click the file. On Windows, right-click it, choose **Extract All...**, and click **Extract**.
3. Open a terminal and go to the lab's folder. That's Terminal on a Mac, and PowerShell on Windows. `cd` means change directory.

   On a Mac:

   ```bash
   cd ~/Downloads/Network-Security-main/watch-arp
   ```

   On Windows:

   ```powershell
   cd "$HOME\Downloads\Network-Security-main\Network-Security-main\watch-arp"
   ```

4. Type `ls` to list the files.

**It worked if** you see `compose.yaml` and `Dockerfile`, and a folder called `captures`. In the video, the folder has a shorter path, and there's no `Dockerfile` in it.
That file tells Docker how to make the lab's computers, so you don't need anything else.

## Step 1. Start the lab

```
docker compose up -d
```

The first time, Docker makes the four computers, and that can take a few minutes. **It worked if** you see **Started** four times.

Now open two terminal windows in this folder, one for each computer. In window 1:

```
docker compose exec scanner bash
```

In window 2:

```
docker compose exec boxoffice bash
```

**It worked if** window 1 starts with `root@scanner` and window 2 with `root@boxoffice`.

## Step 2. Clear the list

A computer keeps the addresses that it already found in a list, the **ARP cache**. You want that list empty. On `scanner`, type:

```
ip neigh flush dev eth0
ip neigh
```

`neigh` is short for neighbor, `flush` empties the list, and `dev eth0` says which network card. **It worked if** nothing comes back.

## Step 3. Start the recording

On `boxoffice`, type:

```
tcpdump -i eth0 -n -w /captures/arp.pcap
```

- `-i eth0` picks the network card.
- `-n` keeps the addresses as numbers.
- `-w` writes it all to a file, in a folder that your real computer can open too.

**It worked if** it says `listening on eth0`. Leave that window alone.

## Step 4. Send one ping

On `scanner`, type:

```
ping -c 2 10.10.1.20
```

**It worked if** the end says `2 packets transmitted, 2 received, 0% packet loss`.

Go to `boxoffice` right away and press `Ctrl + C`, so the recording stops. That's the Control key on a Mac too. In the video it says
`6 packets captured`. If you wait a little longer, you get a few more.

## Step 5. Find the question and the answer

1. On your real computer, open Wireshark, choose **File**, **Open**, and pick `arp.pcap` in the folder `captures`.
2. Type this in the bar at the top and press **Enter**. ICMP is what ping uses:

   ```
   arp or icmp
   ```

3. Click the first row, the **request**: `Who has 10.10.1.20? Tell 10.10.1.10`. Open the **Ethernet** line below. The source is the scanner's MAC address,
   and it ends in `0a`. The destination is `ff:ff:ff:ff:ff:ff`, the broadcast address, so everybody got the question.
4. Click the second row, the **reply**: `10.10.1.20 is at 02:00:0a:0a:01:14`. Look at the destination. It only went to the scanner.
5. Open one of the pings under it. It has the same two MAC addresses.

**It worked if** you see the request, the reply, and then the ping: two requests and two replies. `printer` and `web` got the question too, but it wasn't
their address, so they stayed quiet.

## Step 6. Ask again

1. On `scanner`, look at the list again:

   ```
   ip neigh
   ```

   **It worked if** there's a line in it now:

   ```
   10.10.1.20 dev eth0 lladdr 02:00:0a:0a:01:14 REACHABLE
   ```

   `REACHABLE` means that the answer is still fresh. `STALE` means it's older, and Linux checks it the next time it's needed. Both are fine.

2. On `boxoffice`, start a new recording with a new name:

   ```
   tcpdump -i eth0 -n -w /captures/arp2.pcap
   ```

3. On `scanner`, ping again:

   ```
   ping -c 2 10.10.1.20
   ```

4. Stop the recording with `Ctrl + C`, open `arp2.pcap` in Wireshark, and use the same filter.

**It worked if** there's no question to everybody this time, just the ping. The scanner looked in its own list first, and the answer was already there.

## Clean up

Type `exit` in both windows, and then:

```
docker compose down
```

Your recordings stay in `captures`. To remove the lab's image too, use `docker compose down --rmi all`.

## Troubleshooting

| What you see | What to do |
|---|---|
| The question to everybody is there again, the second time | The scanner's list was empty. You probably ran the flush again, or you restarted the lab in between |
| `boxoffice` asks for the scanner's address, straight to the scanner and not to everybody | That's normal. Linux checks now and then if what it wrote down is still true |
| ARP rows from `printer` or `web` | Also normal. Each computer says hello when it starts. Wait a few seconds after `up` before you record |
| `0 packets captured` | The ping was sent before the recording ran, or after you stopped it. Start `tcpdump` again, wait for the `listening` line, and then ping |
| `Cannot connect to the Docker daemon`, or `failed to connect to the docker API` | Docker Desktop isn't running. Open it, give it a minute, and try again |
| `no configuration file provided: not found` | You're in the wrong folder. Go to the folder that has `compose.yaml` in it |
| `The container name "/scanner" is already in use` | Another lab is still running. Go to that lab's folder and run `docker compose down` |
| `Pool overlaps with other one on this address space` | The same: another lab uses these addresses. Take it down first |
| The first start stops at `apt-get update` | Check your internet, turn off a VPN if you use one, and try again |
