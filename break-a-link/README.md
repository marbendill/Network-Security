# Lab 17: Turn on OSPF, then break a link

You have three routers that find each other and build their own directions. Then you break a link, and you watch them find another way. These are the files and commands of the video, and they're
the same on Windows and on a Mac.

**What we tried ourselves:** every `docker` command below, with Docker Desktop on a Mac, on December 30, 2026. The version for Intel and AMD processors builds and its
programs start. We did **not** try it on a Windows computer. The lab uses a kind of network called macvlan. [Docker's page](https://docs.docker.com/engine/network/drivers/macvlan/)
says that it isn't supported in Docker Desktop. It worked in ours.

## What you need

- **Docker Desktop**, installed and running. On Windows, use [our Docker guide](../windows-docker/README.md). On a Mac, use [Lab 1](../docker-on-mac/README.md).
- Internet for the first start. After that, the lab runs without it.

There are three places, and each one has a router. Each router has a link to the other two, so there are always two ways to get across:

```
pc1 ------ r1 ============== r2 ------ pc2
             \              /
              \            /
               ===  r3  ===
```

| Link | Addresses |
|---|---|
| `pc1` and `r1` | `10.50.0.200` and `10.50.0.193` |
| `r1` and `r2` | `10.50.0.249` and `10.50.0.250` |
| `r1` and `r3` | `10.50.0.253` and `10.50.0.254` |
| `r2` and `r3` | `10.60.1.1` and `10.60.1.2` |
| `r2` and `pc2` | `10.60.0.1` and `10.60.0.10` |

**OSPF**, Open Shortest Path First, is a set of rules for routers to share a map of the network, so each one can work out the best path. The settings for it are already in the lab files, at the end of
`compose.yaml`.

## Get the files

1. Open <https://github.com/marbendill/Network-Security>, click the green **Code** button, and then **Download ZIP**.
2. Unzip it. On a Mac, double-click the file. On Windows, right-click it, choose **Extract All...**, and click **Extract**.
3. Open a terminal and go to the lab's folder. That's Terminal on a Mac, and PowerShell on Windows. `cd` means change directory.

   On a Mac:

   ```bash
   cd ~/Downloads/Network-Security-main/break-a-link
   ```

   On Windows:

   ```powershell
   cd "$HOME\Downloads\Network-Security-main\Network-Security-main\break-a-link"
   ```

4. Type `ls` to list the files.

**It worked if** you see `compose.yaml` and `Dockerfile`. In the video, the folder has a shorter path.

**Make the window wide**, about 130 characters. One of the tables is wide, and it's hard to read when the lines break.

## Step 1. Start OSPF

```
docker compose up -d
```

The first time, Docker makes the five computers, and that can take a few minutes. **It worked if** you see **Started** five times.

Each router has **FRRouting** on it, a free set of routing programs. Start it on all three:

```
docker compose exec r1 /usr/lib/frr/frrinit.sh start
docker compose exec r2 /usr/lib/frr/frrinit.sh start
docker compose exec r3 /usr/lib/frr/frrinit.sh start
```

**It worked if** each one says `Started watchfrr`. In the video, that's the only line. You can get a few more around it.

Give them about a minute. They have to say hello, swap their maps, and do the math.

## Step 2. Who are the neighbors, and what did they learn?

Go inside `r1`:

```
docker compose exec r1 bash
```

`vtysh` is how you talk to FRRouting, and `-c` means run this one command:

```
vtysh -c "show ip ospf neighbor"
```

**It worked if** you see two lines, and both have the word `Full` under **State**. This is the start of ours:

```
Neighbor ID     Pri State           Up Time         Dead Time Address
2.2.2.2           1 Full/-          40.273s           31.971s 10.50.0.250
3.3.3.3           1 Full/-          40.273s           34.219s 10.50.0.254
```

`2.2.2.2` is `r2`, and `3.3.3.3` is `r3`. Those are name tags, not addresses. `Full` means that they've finished swapping maps.

Now look at what `r1` learned:

```
vtysh -c "show ip route ospf"
```

Skip the list of codes at the top, and find the line for `10.60.0.0/24`. That's the network of `pc2`:

```
O>* 10.60.0.0/24 [110/20] via 10.50.0.250, to-r2, weight 1, 00:00:57
```

**It worked if** yours says `via 10.50.0.250`. That's `r2`, straight across. The `O` means that it came from OSPF. You didn't type that line.

## Step 3. Trace the path

Open a **second** terminal, go to the same folder, and go inside `pc1`:

```
docker compose exec pc1 bash
```

```
traceroute -n 10.60.0.10
```

**It worked if** you see three addresses: `r1`, `r2`, and `pc2`. The times are different on yours:

```
 1  10.50.0.193  0.005 ms  0.003 ms  0.017 ms
 2  10.50.0.250  0.002 ms  0.001 ms  0.015 ms
 3  10.60.0.10  0.002 ms  0.048 ms  0.003 ms
```

Keep this on your screen.

## Step 4. Break the link

Go back to the window of `r1`. The network card that goes to `r2` is called `to-r2`. Turn it off, as if somebody pulled the cable:

```
ip link set to-r2 down
```

If it worked, it says nothing.

## Step 5. Let it heal

Give it up to a minute. It can be a lot faster than that. Then look again, still on `r1`:

```
vtysh -c "show ip ospf neighbor"
vtysh -c "show ip route ospf"
```

**It worked if** there's only one neighbor left, `3.3.3.3`, and the line for `10.60.0.0/24` now says `via 10.50.0.254`. That's `r3`:

```
O>* 10.60.0.0/24 [110/30] via 10.50.0.254, to-r3, weight 1, 00:00:33
```

The routers found the longer way, and you didn't have to touch a thing.

## Step 6. Trace it again

On `pc1`:

```
traceroute -n 10.60.0.10
```

**It worked if** there are four addresses now, and `10.50.0.254` is the second one:

```
 1  10.50.0.193  0.005 ms  0.004 ms  0.003 ms
 2  10.50.0.254  0.002 ms  0.003 ms  0.002 ms
 3  10.60.1.1  0.002 ms  0.001 ms  0.013 ms
 4  10.60.0.10  0.001 ms  0.001 ms  0.002 ms
```

`10.60.1.1` isn't a new router. It's `r2` again. You came in by its other door, so it answers with its other address.

**Do you want to see it heal the other way?** Type this on `r1`, give it a minute, and trace it one more time. The short path is back:

```
ip link set to-r2 up
```

## Clean up

Type `exit` in each window, and then:

```
docker compose down
```

To remove the lab's image too, use `docker compose down --rmi all`.

## Troubleshooting

| What you see | What to do |
|---|---|
| The neighbor table is empty, or a router is missing in it | One of your routers probably isn't running FRRouting yet. Run the three commands from step 1 again, with `restart` where the `start` was. Wait a minute, and look again |
| The second traceroute shows stars, or stops early | You're just too fast. Wait until the full minute is up, and try it one more time |
| `Cannot connect to the Docker daemon`, or `failed to connect to the docker API` | Docker Desktop isn't running. Open it, give it a minute, and try again |
| `no configuration file provided: not found` | You're in the wrong folder. Go to the folder that has `compose.yaml` in it |
| The container name `/r1` or `/pc1` `is already in use` | Another lab is still running. Go to that lab's folder and run `docker compose down` |
| `Pool overlaps with other one on this address space` | The same: another lab uses these addresses. Take it down first |
| It says that something in `compose.yaml` isn't allowed | Your Docker Desktop is probably too old for this file. Update it and try again |
| The first start stops at `apt-get update` | Check your internet, turn off a VPN if you use one, and try again |
