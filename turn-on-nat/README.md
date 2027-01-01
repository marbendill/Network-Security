# Lab 19: Turn on NAT and watch your address change

You have a router that doesn't do NAT yet, so a web page doesn't load. You turn NAT on with one rule, and then you catch the same packet before and after the router changes it. These are the files and
commands of the video, and they're the same on Windows and on a Mac.

**What we tried ourselves:** every command in the steps below, with Docker Desktop on a Mac, on December 31, 2026. The clicks in Wireshark are the ones from the video, and we did those with the same lab. The version for Intel and AMD processors builds and its
programs start. We did **not** try it on a Windows computer. The lab uses a kind of network called macvlan.
[Docker's page](https://docs.docker.com/engine/network/drivers/macvlan/) says that it isn't supported in Docker Desktop. It worked in ours.

## What you need

- **Docker Desktop**, installed and running. On Windows, use [our Docker guide](../windows-docker/README.md). On a Mac, use [Lab 1](../docker-on-mac/README.md).
- **Wireshark**, the program that lets you read a recording, from <https://www.wireshark.org/download.html>.
- Internet for the first start. After that, the lab runs without it.

**Only record traffic on a network that you own, or where you have permission in writing.** This lab is yours, so here you're fine.

**NAT** is Network Address Translation. That's when a router swaps a private address for a public one. There are three computers:

```
staff1 ------ (inside) r1 (outside) ------ outside-web
```

| Computer | IP address | What it is |
|---|---|---|
| `staff1` | `10.50.0.140` | A staff computer with a private address, so it only works inside |
| `r1` | `10.50.0.129` inside, `203.0.113.10` outside | The router. Its two network cards are called `inside` and `outside` |
| `outside-web` | `203.0.113.80` | A web server. It stands in for the internet, and nothing here touches the real one |

## Get the files

1. Open <https://github.com/marbendill/Network-Security>, click the green **Code** button, and then **Download ZIP**.
2. Unzip it. On a Mac, double-click the file. On Windows, right-click it, choose **Extract All...**, and click **Extract**.
3. Open a terminal and go to the lab's folder. That's Terminal on a Mac, and PowerShell on Windows. `cd` means change directory.

   On a Mac:

   ```bash
   cd ~/Downloads/Network-Security-main/turn-on-nat
   ```

   On Windows:

   ```powershell
   cd "$HOME\Downloads\Network-Security-main\Network-Security-main\turn-on-nat"
   ```

4. Type `ls` to list the files.

**It worked if** you see `compose.yaml` and `Dockerfile`, and a folder called `captures`. In the video, the folder has a shorter path, and there's no `Dockerfile` in it.
That file tells Docker how to make the lab's computers, so you don't need anything else.

## Step 1. Try it without NAT

```
docker compose up -d
```

The first time, Docker makes the three computers, and that can take a few minutes. **It worked if** you see **Started** three times.

Now ask for the web page from `staff1`. It gives up after five seconds:

```
docker compose exec staff1 curl --connect-timeout 5 http://203.0.113.80
```

It fails, and that's what you want to see. Docker may print a hint about Gordon under it, and you can leave that alone.

```
curl: (28) Connection timed out after 5003 milliseconds
```

So is the router broken? No, your request made it all the way there. Ask the web server how it would send an answer back:

```
docker compose exec outside-web ip route
```

**It worked if** there's only one line, for its own network:

```
203.0.113.0/24 dev eth0 proto kernel scope link src 203.0.113.80
```

There's nothing for `10.50`, so the answer has no way back. The real internet works the same way, because thousands of networks use the same private addresses.

## Step 2. Turn on NAT

In the same window, go inside the router:

```
docker compose exec r1 bash
```

**It worked if** the line starts with `root@r1`. Then type this rule, all on one line:

```
iptables -t nat -A POSTROUTING -o outside -j SNAT --to-source 203.0.113.10
```

- `iptables` is the program that changes packets on Linux, and `-t nat` picks the NAT table.
- `-A POSTROUTING` adds a rule for right before a packet leaves.
- `-o outside` means only the packets that go out that door.
- `-j SNAT` swaps the source, so who it's from.
- `--to-source` is the new address, the router's public one.

**It worked if** it says nothing. In other guides you might see `MASQUERADE` there. It does the same job for a router whose public address can change. Ours stays the same, so we name it.

## Step 3. Record both sides and load the page

1. Still on `r1`, start a recording on the inside:

   ```
   tcpdump -n -i inside -w /captures/inside.pcap tcp port 80
   ```

   `-n` keeps the numbers, `-i` picks the door, `-w` writes a file, and `tcp port 80` is web traffic only. **It worked if** it says `listening on inside`.

2. Open a **second** terminal, go to the same folder, and go inside the router there too:

   ```
   docker compose exec r1 bash
   ```

3. Start the other recording. Two words are different, the door and the file:

   ```
   tcpdump -n -i outside -w /captures/outside.pcap tcp port 80
   ```

4. Open a **third** terminal, go to the same folder, and ask for the page again:

   ```
   docker compose exec staff1 curl http://203.0.113.80
   ```

**It worked if** the page prints. It's the same computer and the same website, and one rule made the difference:

```
<h1>Hello from outside-web</h1>
<p>You made it to the pretend internet.</p>
```

## Step 4. Look at the router's table

Do this one quickly, because the router erases finished conversations after about two minutes. In the third window, type:

```
docker compose exec r1 conntrack -L -p tcp
```

Look for the line that ends with `[ASSURED] mark=0 use=1`. In ours, it's this one:

```
tcp      6 119 TIME_WAIT src=10.50.0.140 dst=203.0.113.80 sport=39522 dport=80 src=203.0.113.80 dst=203.0.113.10 sport=80 dport=39522 [ASSURED] mark=0 use=1
```

- The **first half** is how the packet started: from `10.50.0.140` to `203.0.113.80`.
- The **second half** is the answer that the router expects: from `203.0.113.80` to `203.0.113.10`.

So when an answer shows up, the router knows it's really for `staff1`. If you were fast, there's a second line with `[UNREPLIED]`. That's your failed try from step 1.

## Step 5. Before and after

1. Press `Ctrl + C` in the first and the second window, so both recordings stop. That's the Control key on a Mac too. Ours said `10 packets captured` in both.
2. On your real computer, open Wireshark, choose **File**, **Open**, and pick `inside.pcap` in the folder `captures`. Open `outside.pcap` in a second Wireshark window, and put the two next to each other. If your Wireshark
   only has one window, look at one file after the other.
3. Click the first row in each one, the `[SYN]`. That's the "hello" of a new connection.
4. Compare the **Source**. On the inside it's `10.50.0.140`, and on the outside it's `203.0.113.10`. The **Destination** is `203.0.113.80` in both.
5. Open the line **Transmission Control Protocol** in both, and compare the **Source Port**. It's probably the same number, because Linux keeps your port if it can. If another computer is already using it,
   the router picks a new one, and that's how it tells two computers apart.

**It worked if** only the source address is different. The website only ever saw `203.0.113.10`, and it has no idea that `staff1` exists. That's how a whole house can share just one address.

## Clean up

Type `exit` in both router windows, and then, in the lab's folder:

```
docker compose down
```

The rule goes away with the lab, and your two recordings stay in `captures`. To remove the lab's image too, use `docker compose down --rmi all`.

## Troubleshooting

| What you see | What to do |
|---|---|
| The page still doesn't load after the rule | You probably have a typo in it, in the word `outside` or in the address. The fastest fix: `exit`, then `docker compose down`, start again, and add the rule once |
| The table is empty, or your line isn't in it | You waited too long. Load the page again, and list it right after you see the page |
| `0 packets captured` | The recording started too late, or you stopped it too fast. Start `tcpdump` again, wait for the `listening` line, do the step, and wait two seconds before you press `Ctrl + C` |
| `Cannot connect to the Docker daemon`, or `failed to connect to the docker API` | Docker Desktop isn't running. Open it, give it a minute, and try again |
| `no configuration file provided: not found` | You're in the wrong folder. Go to the folder that has `compose.yaml` in it |
| The container name `/staff1` or `/r1` `is already in use` | Another lab is still running. Go to that lab's folder and run `docker compose down` |
| `Pool overlaps with other one on this address space` | The same: another lab uses these addresses. Take it down first |
| It says that something in `compose.yaml` isn't allowed | Your Docker Desktop is probably too old for this file. Update it and try again |
| The first start stops at `apt-get update` | Check your internet, turn off a VPN if you use one, and try again |
