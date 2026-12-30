# Lab 16: Add static routes by hand, in both directions

You connect two networks through two routers, by typing the routes yourself. And you find out which direction is broken when it doesn't work. These are the files and commands of
the video, and they're the same on Windows and on a Mac.

**What we tried ourselves:** every `docker` command below, with Docker Desktop on a Mac, on December 30, 2026. The version for Intel and AMD processors builds and its
programs start. We did **not** try it on a Windows computer. The lab uses a kind of network called macvlan. [Docker's page](https://docs.docker.com/engine/network/drivers/macvlan/)
says that it isn't supported in Docker Desktop. It worked in ours.

## What you need

- **Docker Desktop**, installed and running. On Windows, use [our Docker guide](../windows-docker/README.md). On a Mac, use [Lab 1](../docker-on-mac/README.md).
- Internet for the first start. After that, the lab runs without it.

There are two locations, and a link between them:

```
pc1 ---------- r1 ---------------- r2 ---------- pc2
10.50.0.200    10.50.0.193         10.60.0.1     10.60.0.10
               10.50.0.249 ------- 10.50.0.250
```

`r1` and `r2` are routers. A **router** joins networks, and it keeps a list, the **routing table**, that says which way each network is. Right now, both lists are missing the other building.

## Get the files

1. Open <https://github.com/marbendill/Network-Security>, click the green **Code** button, and then **Download ZIP**.
2. Unzip it. On a Mac, double-click the file. On Windows, right-click it, choose **Extract All...**, and click **Extract**.
3. Open a terminal and go to the lab's folder. That's Terminal on a Mac, and PowerShell on Windows. `cd` means change directory.

   On a Mac:

   ```bash
   cd ~/Downloads/Network-Security-main/static-routes
   ```

   On Windows:

   ```powershell
   cd "$HOME\Downloads\Network-Security-main\Network-Security-main\static-routes"
   ```

4. Type `ls` to list the files.

**It worked if** you see `compose.yaml` and `Dockerfile`. In the video, the folder has a shorter path.

You're going to have four terminal windows open, one for each computer. Go to this folder in each one.

## Step 1. Start it, and watch it fail

```
docker compose up -d
```

The first time, Docker makes the four computers, and that can take a few minutes. **It worked if** you see **Started** four times.

Go inside `pc1`, and ping `pc2`:

```
docker compose exec pc1 bash
```

```
ping -c 3 10.60.0.10
```

It fails, and that's what you want to see:

```
From 10.50.0.193 icmp_seq=1 Destination Net Unreachable
```

`10.50.0.193` is `r1`. So your own router got the packet, and it doesn't know where to send it.

## Step 2. Tell r1 the way

Open a **second** window and go inside `r1`:

```
docker compose exec r1 bash
```

```
ip route
```

There are two lines, one for each network that `r1` is plugged into, and nothing for `10.60`. Add the missing one, and look again:

```
ip route add 10.60.0.0/24 via 10.50.0.250
ip route
```

The first address is the network you want to get to. `via` means by way of, so `10.50.0.250` is the next router, `r2`. Always use the neighbor's address there, not your own.

**It worked if** there's a third line:

```
10.60.0.0/24 via 10.50.0.250 dev to-r2
```

## Step 3. Ping again

Go back to `pc1` and run the same ping:

```
ping -c 3 10.60.0.10
```

It still fails, but it's a different kind of failure. There's no error message, and at the end it says `3 packets transmitted, 0 received, 100% packet loss`. So your packet left the building. Where did it go?

## Step 4. Look on the other side

1. Open a **third** window and go inside `pc2`:

   ```
   docker compose exec pc2 bash
   ```

2. Start `tcpdump`, a program that prints the packets that come and go. `-n` shows addresses as numbers, `-i eth0` picks the network card, and `icmp` is what ping uses:

   ```
   tcpdump -n -i eth0 icmp
   ```

   **It worked if** it says `listening on eth0`.

3. Leave that running, and ping again from `pc1`:

   ```
   ping -c 3 10.60.0.10
   ```

4. Look at `pc2`. The lines start with a time, and then they say this, three times:

   ```
   IP 10.50.0.200 > 10.60.0.10: ICMP echo request
   IP 10.60.0.10 > 10.50.0.200: ICMP echo reply
   IP 10.60.0.1 > 10.60.0.10: ICMP net 10.50.0.200 unreachable
   ```

5. Press `Ctrl + C` to stop. That's the Control key on a Mac too.

So the request got there, and `pc2` answered. The third line is your clue: that's `r2`, and it doesn't know where `10.50.0.200` is. You built a road in one direction only.

That's the most common mistake with routes you type by hand. The way there and the way back are two separate things, and you need both.

## Step 5. Give r2 the way back

Open a **fourth** window and go inside `r2`. You type the mirror image:

```
docker compose exec r2 bash
```

```
ip route add 10.50.0.0/24 via 10.50.0.249
ip route
```

**It worked if** there's a line for `10.50.0.0/24 via 10.50.0.249`. It covers the whole first location, because all of its addresses start with `10.50.0`.

## Step 6. Ping, then trace the path

On `pc1`:

```
ping -c 3 10.60.0.10
```

**It worked if** you get three replies. The question gets there, and the answer gets back. Now look at the path:

```
traceroute -n 10.60.0.10
```

**It worked if** you see these three addresses. The times are different on yours:

```
 1  10.50.0.193  0.006 ms  0.003 ms  0.005 ms
 2  10.50.0.250  0.001 ms  0.002 ms  0.003 ms
 3  10.60.0.10  0.001 ms  0.003 ms  0.002 ms
```

Line one is `r1`, line two is `r2`, and line three is `pc2`. Traceroute doesn't show you the way back. But the answers from `r2` and `pc2` had to come home on it.

## Clean up

Type `exit` in each window, and then:

```
docker compose down
```

The routes you typed are gone too, so you can start fresh any time. To remove the lab's image too, use `docker compose down --rmi all`.

## Troubleshooting

| What you see | What to do |
|---|---|
| `Error: Nexthop has invalid gateway.` | You typed an address that this router can't reach directly. `r1` uses `10.50.0.250`, and `r2` uses `10.50.0.249` |
| `RTNETLINK answers: File exists` | There's a line for that network already. If it's the wrong one, type the same command with `del` in place of `add`, and then put the right one in |
| `Cannot connect to the Docker daemon`, or `failed to connect to the docker API` | Docker Desktop isn't running. Open it, give it a minute, and try again |
| `no configuration file provided: not found` | You're in the wrong folder. Go to the folder that has `compose.yaml` in it |
| The container name `/r1` or `/pc1` `is already in use` | Another lab is still running. Go to that lab's folder and run `docker compose down` |
| `Pool overlaps with other one on this address space` | The same: another lab uses these addresses. Take it down first |
| It says that something in `compose.yaml` isn't allowed | Your Docker Desktop is probably too old for this file. Update it and try again |
| The first start stops at `apt-get update` | Check your internet, turn off a VPN if you use one, and try again |

Only record traffic on a network that you own, or where you have permission in writing. This lab is yours, so here you're fine.
