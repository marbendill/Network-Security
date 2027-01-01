# Lab 20: DHCP and DNS in Wireshark: get an address, then look up a name

You start with a computer that has no address at all. You watch it ask for one, you give a website a name, and you look that name up. Then you find every message in Wireshark. These are the files and commands of the
video, and they're the same on Windows and on a Mac. In one command we added quotation marks, because PowerShell on Windows needs them.

**What we tried ourselves:** every command in the steps below, with Docker Desktop on a Mac, on December 31, 2026. The clicks in Wireshark are the ones from the video, and we did those with the same lab. The version for Intel and AMD processors builds and its
programs start. We did **not** try it on a Windows computer. The lab uses a kind of network called macvlan.
[Docker's page](https://docs.docker.com/engine/network/drivers/macvlan/) says that it isn't supported in Docker Desktop. It worked in ours.

## What you need

- **Docker Desktop**, installed and running. On Windows, use [our Docker guide](../windows-docker/README.md). On a Mac, use [Lab 1](../docker-on-mac/README.md).
- **Wireshark**, the program that lets you read a recording, from <https://www.wireshark.org/download.html>.
- Internet for the first start. After that, the lab runs without it.

**Only record traffic on a network that you own, or where you have permission in writing.** This lab is yours, so here you're fine.

| Computer | IP address | What it does |
|---|---|---|
| `server` | `10.50.0.229` | It hands out addresses, and it knows the names |
| `client` | none yet | It asks for an address, and then for a name |

- **DHCP**, the Dynamic Host Configuration Protocol, hands out addresses and settings. This server can give out three addresses, from `10.50.0.236` to `10.50.0.238`.
- **DNS**, the Domain Name System, turns a name into an address.

The router would be at `10.50.0.225`. There isn't one running in this lab, but the server still tells you about it.

## Get the files

1. Open <https://github.com/marbendill/Network-Security>, click the green **Code** button, and then **Download ZIP**.
2. Unzip it. On a Mac, double-click the file. On Windows, right-click it, choose **Extract All...**, and click **Extract**.
3. Open a terminal and go to the lab's folder. That's Terminal on a Mac, and PowerShell on Windows. `cd` means change directory.

   On a Mac:

   ```bash
   cd ~/Downloads/Network-Security-main/names
   ```

   On Windows:

   ```powershell
   cd "$HOME\Downloads\Network-Security-main\Network-Security-main\names"
   ```

4. Type `ls` to list the files.

**It worked if** you see `compose.yaml` and `Dockerfile`, and a folder called `captures`. In the video, the folder has a shorter path, and there's no `Dockerfile` in it.
That file tells Docker how to make the lab's computers, so you don't need anything else.

## Step 1. Start the lab and the recording

1. Start it:

   ```
   docker compose up -d
   ```

   The first time, Docker makes the two computers, and that can take a few minutes. **It worked if** you see **Started** for `client` and `server`.

2. Make sure that `client` really has nothing. `eth0` is its network card:

   ```
   docker compose exec client ip address show eth0
   ```

   **It worked if** there's a line with `link/ether`, that's the hardware address, and no line that starts with `inet`. So there's no IP address.

3. Start the recording on the server:

   ```
   docker compose exec server tcpdump -i eth0 -w /captures/names.pcap
   ```

   `-i eth0` picks the network card, and `-w` writes it all to a file. **It worked if** it says `listening on eth0`. Leave this window alone.

## Step 2. Ask for an address

Open a **second** terminal and go to the same folder. `dhclient` is the program that asks for an address, and `-v` means: tell me what you're doing.

```
docker compose exec client dhclient -v eth0
```

It prints a lot. These are the lines you want, and yours can have another address and other numbers:

```
DHCPDISCOVER on eth0 to 255.255.255.255 port 67 interval 3 (xid=0xcf4f6b43)
DHCPOFFER of 10.50.0.238 from 10.50.0.229
DHCPREQUEST for 10.50.0.238 on eth0 to 255.255.255.255 port 67 (xid=0x436b4fcf)
DHCPACK of 10.50.0.238 from 10.50.0.229 (xid=0xcf4f6b43)
bound to 10.50.0.238 -- renewal in 1789 seconds.
```

- **Discover**: is there a server?
- **Offer**: you can have this address.
- **Request**: I'll take it, thank you.
- **ACK**, for acknowledge: it's yours.

**It worked if** the last line says `bound to` and an address from `10.50.0.236` to `10.50.0.238`. If the four words are in another order on your screen, that's okay. The recording shows you the real order.

## Step 3. Give the website a name

1. Still in the second window, go inside the server:

   ```
   docker compose exec server bash
   ```

   **It worked if** the line starts with `root@server`.

2. Add a line to the server's list of names:

   ```
   echo "10.50.0.230 tickets.ghostlobby.test" >> /etc/ghostlobby.hosts
   ```

   You need both `>` signs. Two of them add a line at the end, and just one replaces the whole file.

3. Look at the file:

   ```
   cat /etc/ghostlobby.hosts
   ```

   **It worked if** your line is at the end:

   ```
   10.50.0.229 server.ghostlobby.test
   10.50.0.230 tickets.ghostlobby.test
   ```

   That becomes an **A record**, the kind that connects a name to an address. Ghost Lobby is our made-up music venue, and this is its ticket page. There's no real page in this lab, only the name.

4. The server read that file when it started, so it doesn't know about your line yet. `dnsmasq` is the program that does both jobs, and this tells it to read its files again:

   ```
   pkill -HUP dnsmasq
   ```

   It says nothing. Then get back out:

   ```
   exit
   ```

## Step 4. Look it up

`dig` is the program for DNS questions. The address after the `@` is the server that you ask:

```
docker compose exec client dig "@10.50.0.229" tickets.ghostlobby.test
```

In the video I type it without the quotation marks. That works in Terminal on a Mac, but PowerShell reads an `@` in its own way and stops with an error. With them, it works in both. We tried that
with PowerShell on a Mac.

**It worked if** there's `status: NOERROR` near the top, and this under `ANSWER SECTION`:

```
tickets.ghostlobby.test. 0	IN	A	10.50.0.230
```

## Step 5. Find it all in Wireshark

1. Go back to the first window, wait two seconds, and press `Ctrl + C`. That's the Control key on a Mac too.
2. On your real computer, open Wireshark, choose **File**, **Open**, go into the folder `captures`, and double-click `names.pcap`.
3. Type this in the bar at the top and press **Enter**:

   ```
   dhcp or dns
   ```

   **It worked if** you see six rows: Discover, Offer, Request, ACK, and then the question and the answer of the lookup. If `dhclient` had to ask more than once, you have a few more.

4. Click the **Discover**. The source is `0.0.0.0`, because `client` didn't have an address yet. The destination is `255.255.255.255`, and that means everybody on this network.
5. Click the **Offer**, and open the line **Dynamic Host Configuration Protocol** in the middle. Scroll down to the options, and open these three:

   | Option | What it says |
   |---|---|
   | Router | `10.50.0.225` |
   | Domain Name Server | `10.50.0.229`, so the server gave out its own address |
   | IP Address Lease Time | 3600 seconds, so `client` can keep the address for an hour |

6. Click the last row, the DNS answer. Open **Domain Name System**, and then **Answers**.

**It worked if** you see `tickets.ghostlobby.test` and `10.50.0.230`. So four messages got `client` an address, and two turned a name into a number. Your own computer does the same kind of thing when it joins a
network and opens a website.

## Clean up

In the lab's folder:

```
docker compose down
```

Your recording stays in `captures`. To remove the lab's image too, use `docker compose down --rmi all`.

## Troubleshooting

| What you see | What to do |
|---|---|
| There's no offer | `server` probably isn't running. Type `docker compose ps` and look for it in the list. If it's not there, run `docker compose up -d` again |
| `dig` says `status: NXDOMAIN` | The server doesn't know that name. You have a typo in the file, or you skipped the `pkill` step |
| PowerShell says something about the splatting operator | The quotation marks around `"@10.50.0.229"` are missing |
| The recording has other rows too, like ARP | That's normal. The filter hides them |
| `0 packets captured` | The recording started too late, or you stopped it too fast. Start `tcpdump` again, wait for the `listening` line, do the step, and wait two seconds before you press `Ctrl + C` |
| `Cannot connect to the Docker daemon`, or `failed to connect to the docker API` | Docker Desktop isn't running. Open it, give it a minute, and try again |
| `no configuration file provided: not found` | You're in the wrong folder. Go to the folder that has `compose.yaml` in it |
| The container name `/server` or `/client` `is already in use` | Another lab is still running. Go to that lab's folder and run `docker compose down` |
| `Pool overlaps with other one on this address space` | The same: another lab uses these addresses. Take it down first |
| It says that something in `compose.yaml` isn't allowed | Your Docker Desktop is probably too old for this file. Update it and try again |
| The first start stops at `apt-get update` | Check your internet, turn off a VPN if you use one, and try again |
