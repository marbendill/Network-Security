# Lab 14: Build a network with four subnets and one router

You run a small network with four subnets and one router. A message fails between two rooms, you find what's missing, and you fix it. These are the files and
commands of the video, and they're the same on Windows and on a Mac.

**What we tried ourselves:** every `docker` command below, with Docker Desktop on a Mac, on December 30, 2026. The version for Intel and AMD processors builds and its
programs start. We did **not** try it on a Windows computer. The lab uses a kind of network called macvlan. [Docker's page](https://docs.docker.com/engine/network/drivers/macvlan/)
says that it isn't supported in Docker Desktop. It worked in ours.

## What you need

- **Docker Desktop**, installed and running. On Windows, use [our Docker guide](../windows-docker/README.md). On a Mac, use [Lab 1](../docker-on-mac/README.md).
- Internet for the first start. After that, the lab runs without it.

This is a small venue for music and gaming. A **subnet** is a smaller network cut out of a bigger one, and there are four:

| Subnet | Its addresses | Who's in it | The router's address there |
|---|---|---|---|
| Fans | `10.50.0.0/25` | `fan1` `10.50.0.10`, `fan2` `10.50.0.11` | `10.50.0.1` |
| Staff | `10.50.0.128/26` | `staff1` `10.50.0.140` | `10.50.0.129` |
| Gaming | `10.50.0.192/27` | `pc1` `10.50.0.200` | `10.50.0.193` |
| Servers | `10.50.0.224/28` | `server` `10.50.0.229` | `10.50.0.225` |

The router is called `r1`, and it joins all four. Docker also keeps one address in each network for itself, the last one you could give out.

## Get the files

1. Open <https://github.com/marbendill/Network-Security>, click the green **Code** button, and then **Download ZIP**.
2. Unzip it. On a Mac, double-click the file. On Windows, right-click it, choose **Extract All...**, and click **Extract**.
3. Open a terminal and go to the lab's folder. That's Terminal on a Mac, and PowerShell on Windows. `cd` means change directory.

   On a Mac:

   ```bash
   cd ~/Downloads/Network-Security-main/four-subnets
   ```

   On Windows:

   ```powershell
   cd "$HOME\Downloads\Network-Security-main\Network-Security-main\four-subnets"
   ```

4. Type `ls` to list the files.

**It worked if** you see `compose.yaml` and `Dockerfile`. In the video, the folder has a shorter path.

## Step 1. Start it

```
docker compose up -d
```

The first time, Docker makes the six computers, and that can take a few minutes. **It worked if** you see **Started** six times.

## Step 2. Check the plan

`ipcalc` is a subnet calculator, and it's on the router. Ask it about the fans:

```
docker compose exec r1 ipcalc 10.50.0.0/25
```

You get a lot of numbers. These are the lines you want:

```
HostMin:   10.50.0.1            00001010.00110010.00000000.0 0000001
HostMax:   10.50.0.126          00001010.00110010.00000000.0 1111110
Broadcast: 10.50.0.127          00001010.00110010.00000000.0 1111111
Hosts/Net: 126                   Class A, Private Internet
```

`HostMin` and `HostMax` are the first and the last address you can give out, and 126 devices fit. Now the staff:

```
docker compose exec r1 ipcalc 10.50.0.128/26
```

**It worked if** it goes from `10.50.0.129` to `10.50.0.190`, with room for 62. The fans stop at 127 and the staff starts at 128, so nothing overlaps.

## Step 3. Two fans, then a fan and the staff

Go inside the first fan's device:

```
docker compose exec fan1 bash
```

**It worked if** the line starts with `root@fan1`. Ping the other fan:

```
ping -c 4 10.50.0.11
```

**It worked if** you get four replies. They're in the same subnet, so the message goes straight across. The router doesn't do anything here.

Then try the staff computer:

```
ping -c 4 10.50.0.140
```

This time it fails right away, and that's what you want to see:

```
ping: connect: Network is unreachable
```

## Step 4. Find what's missing

Still on `fan1`, type:

```
ip route
```

It's the list of places this device knows how to get to, and there's only one line, its own subnet:

```
10.50.0.0/25 dev eth0 proto kernel scope link src 10.50.0.10
```

What's missing is a **default gateway**. That's the router a device uses for everything that isn't on its own network. Tell it:

```
ip route add default via 10.50.0.1
```

If it worked, it says nothing. Ping the staff computer again:

```
ping -c 4 10.50.0.140
```

The error is gone, but there are no replies: `4 packets transmitted, 0 received, 100% packet loss`. The message does get there. The staff computer wants to answer, but it doesn't have a gateway
either, so the answer can't leave.

## Step 5. Fix the way back

1. Open a **second** terminal, go to the same folder, and go inside the staff computer:

   ```
   docker compose exec staff1 bash
   ```

2. Give it the same router, but with the address on the staff side:

   ```
   ip route add default via 10.50.0.129
   ```

3. Go back to `fan1` and ping one more time:

   ```
   ping -c 4 10.50.0.140
   ```

**It worked if** you get four replies. They came through the router, there and back.

## Should this even work?

A fan's phone can reach a staff computer now. You don't want that at a real venue. A router's job is to connect networks, so it lets everything through. To stop that, you put rules on it, or you use
a **firewall**, a device that decides what gets through.

## Clean up

Type `exit` in both windows, and then:

```
docker compose down
```

Your changes are gone too, so the next time it starts fresh. To remove the lab's image too, use `docker compose down --rmi all`.

## Troubleshooting

| What you see | What to do |
|---|---|
| The last ping still fails | Type `ip route` on both sides. Each one needs a line that starts with `default`. The fan has to use `10.50.0.1`, and the staff has to use `10.50.0.129` |
| Both lines are right, and it still fails | Type `docker compose ps` in the lab's folder and look for `r1`. Without the router, nothing gets from one subnet to another. If it's missing, run `docker compose up -d` again |
| `RTNETLINK answers: File exists` | There's a default line already. Is it the wrong one? Remove it with `ip route del default`, and add the right one |
| `Cannot connect to the Docker daemon`, or `failed to connect to the docker API` | Docker Desktop isn't running. Open it, give it a minute, and try again |
| `no configuration file provided: not found` | You're in the wrong folder. Go to the folder that has `compose.yaml` in it |
| The container name `/r1` or `/pc1` `is already in use` | Another lab is still running. Go to that lab's folder and run `docker compose down` |
| `Pool overlaps with other one on this address space` | The same: another lab uses these addresses. Take it down first |
| It says that something in `compose.yaml` isn't allowed | Your Docker Desktop is probably too old for this file. Update it and try again |
| The first start stops at `apt-get update` | Check your internet, turn off a VPN if you use one, and try again |
