# Lab 10: Install Wireshark and capture your first packets

You start two small computers, let one ping the other, and record it. Then you open the recording in Wireshark. These are the files and
commands of the video, and they're the same on Windows and on a Mac.

**What we tried ourselves:** every `docker` command below, with Docker Desktop on a Mac, on December 30, 2026. The version for Intel and AMD
processors builds and its programs start. We did **not** try it on a Windows computer.

## What you need

- **Docker Desktop**, installed and running. On Windows, use [our Docker guide](../windows-docker/README.md). On a Mac, use [Lab 1](../docker-on-mac/README.md).
- **Wireshark**, from <https://www.wireshark.org/download.html>.
- Internet for the first start. After that, the lab runs without it.

| Computer | IP address |
|---|---|
| `scanner` | `10.10.1.10` |
| `boxoffice` | `10.10.1.20` |

**Only record traffic on a network that you own, or where you have permission in writing.** This lab is yours, so here you're fine.

## Get the files

1. Open <https://github.com/marbendill/Network-Security>, click the green **Code** button, and then **Download ZIP**.
2. Unzip it. On a Mac, double-click the file. On Windows, right-click it, choose **Extract All...**, and click **Extract**.
3. Open a terminal and go to the lab's folder. That's Terminal on a Mac, and PowerShell on Windows. `cd` means change directory.

   On a Mac:

   ```bash
   cd ~/Downloads/Network-Security-main/first-packets
   ```

   On Windows:

   ```powershell
   cd "$HOME\Downloads\Network-Security-main\Network-Security-main\first-packets"
   ```

4. Type `ls` to list the files.

**It worked if** you see `compose.yaml` and `Dockerfile`, and a folder called `captures`. In the video, the folder has a shorter path, and there's no `Dockerfile` in it.
That file tells Docker how to make the lab's computers, so you don't need anything else.

## Start the recording

```
docker compose up -d
```

The first time, Docker makes the two computers, and that can take a few minutes. **It worked if** you see **Started** for `scanner` and `boxoffice`.

```
docker compose exec boxoffice tcpdump -i eth0 -w /captures/first.pcap
```

`-i eth0` is the network connection it listens on, and `-w` writes to a file. **It worked if** it says `listening on eth0`. Leave this window open.

## Send a ping and stop

Open a **second** terminal, go to the same folder, and type:

```
docker compose exec scanner ping -c 4 10.10.1.20
```

**It worked if** the end says `4 packets transmitted, 4 received, 0% packet loss`.

Go back to the first window and press `Ctrl + C`. That's the Control key on a Mac too. It should say that it captured 8 packets or more. If you
were fast, you can have 20 or 30, because the two computers send a few messages of their own when they start.

## Open it in Wireshark

1. In Wireshark, choose **File**, **Open**, and pick `first.pcap` in the folder `captures`.
2. Click the first row that says **Echo (ping) request**, and open its layers: Ethernet, Internet Protocol, and Internet Control Message Protocol.
3. To see only the pings, type this in the bar at the top and press **Enter**:

   ```
   icmp
   ```

**It worked if** you see eight rows: four requests (type 8) and four replies (type 0).

## Clean up

```
docker compose down
```

Your recording stays in `captures`. To remove the lab's image too, use `docker compose down --rmi all`.

## Troubleshooting

| What you see | What to do |
|---|---|
| `Cannot connect to the Docker daemon`, or `failed to connect to the docker API` | Docker Desktop isn't running. Open it, give it a minute, and try again |
| `no configuration file provided: not found` | You're in the wrong folder. Go to the folder that has `compose.yaml` in it |
| `The container name "/scanner" is already in use` | Another lab is still running. Go to that lab's folder and run `docker compose down` |
| `Pool overlaps with other one on this address space` | The same: another lab uses these addresses. Take it down first |
| The first start stops at `apt-get update` | Check your internet, turn off a VPN if you use one, and try again |
| `0 packets captured` | The ping was sent before the recording ran, or after you stopped it. Start `tcpdump` again, wait for the `listening` line, and then ping |
