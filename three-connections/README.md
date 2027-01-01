# Lab 18: Capture a TCP handshake, a refusal and a timeout

You record three connections. One works, one gets refused, and one times out. After that you can tell them apart by looking at the packets. These are the files and commands of
the video, and they're the same on Windows and on a Mac.

**What we tried ourselves:** every command in the steps below, with Docker Desktop on a Mac, on December 31, 2026. The clicks in Wireshark are the ones from the video, and we did those with the same lab. The version for Intel and AMD processors builds and its
programs start. We did **not** try it on a Windows computer. The lab uses a kind of network called macvlan.
[Docker's page](https://docs.docker.com/engine/network/drivers/macvlan/) says that it isn't supported in Docker Desktop. It worked in ours.

## What you need

- **Docker Desktop**, installed and running. On Windows, use [our Docker guide](../windows-docker/README.md). On a Mac, use [Lab 1](../docker-on-mac/README.md).
- **Wireshark**, the program that lets you read a recording, from <https://www.wireshark.org/download.html>.
- Internet for the first start. After that, the lab runs without it.

**Only record traffic on a network that you own, or where you have permission in writing.** This lab is yours, so here you're fine.

This is a small piece of Ghost Lobby, a made-up music venue. There are three computers, and the router is in the middle:

```
staff1 ------ r1 ------ web
```

| Computer | IP address | What it is |
|---|---|---|
| `staff1` | `10.50.0.140` | The staff computer. You record here, and you connect from here |
| `r1` | `10.50.0.129` and `10.50.0.225` | The router. It connects the two networks |
| `web` | `10.50.0.230` | The web server |
| nobody | `10.50.0.235` | Nothing uses this address |

Normally a router sends back a note when nobody's at an address. We set this one to throw those packets away without a word, the way a lot of firewalls do.

## Get the files

1. Open <https://github.com/marbendill/Network-Security>, click the green **Code** button, and then **Download ZIP**.
2. Unzip it. On a Mac, double-click the file. On Windows, right-click it, choose **Extract All...**, and click **Extract**.
3. Open a terminal and go to the lab's folder. That's Terminal on a Mac, and PowerShell on Windows. `cd` means change directory.

   On a Mac:

   ```bash
   cd ~/Downloads/Network-Security-main/three-connections
   ```

   On Windows:

   ```powershell
   cd "$HOME\Downloads\Network-Security-main\Network-Security-main\three-connections"
   ```

4. Type `ls` to list the files.

**It worked if** you see `compose.yaml` and `Dockerfile`, and a folder called `captures`. In the video, the folder has a shorter path, and there's no `Dockerfile` in it.
That file tells Docker how to make the lab's computers, so you don't need anything else.

## Step 1. Start the lab

```
docker compose up -d
```

The first time, Docker makes the three computers, and that can take a few minutes. **It worked if** you see **Started** three times.

Now go inside the staff computer:

```
docker compose exec staff1 bash
```

Open a **second** terminal, go to the same folder, and type the same line there. **It worked if** both windows start with `root@staff1`. The first one is going to record, and the second one is going to
connect.

## Step 2. The connection that works

1. In the **first** window, start the recording:

   ```
   tcpdump -n -i eth0 -w /captures/connected.pcap host 10.50.0.230
   ```

   - `-n` keeps the addresses and ports as numbers.
   - `-i eth0` picks the network card.
   - `-w` writes it all to a file, in a folder that your real computer can open too.
   - `host` and the address: record only the traffic with the web server.

   **It worked if** it says `listening on eth0`.

2. In the **second** window, ask for the web page. `curl` is like a browser without the pictures:

   ```
   curl http://10.50.0.230
   ```

   **It worked if** the page prints:

   ```
   <h1>Ghost Lobby</h1>
   <p>Welcome! The doors open at 7 PM.</p>
   ```

   You didn't type a port, so it used 80, the normal one for web pages.

3. Go back to the first window, wait two seconds, and press `Ctrl + C`. That's the Control key on a Mac too. Ours said `10 packets captured`.
4. On your real computer, open Wireshark, choose **File**, **Open**, and pick `connected.pcap` in the folder `captures`.
5. Look at the first three rows: `[SYN]`, `[SYN, ACK]` and `[ACK]`. That's the **handshake** of TCP, the Transmission Control Protocol. It's like "Can you hear me?", "Yes, can you hear me?" and "Yes."
6. Now look for the two rows with `FIN` near the end. `FIN` means "I have nothing more to send", and there's one from each side. So that's a clean goodbye.

## Step 3. The connection that gets refused

1. In the first window, press the up arrow, change the file name to `refused.pcap`, and press **Enter**:

   ```
   tcpdump -n -i eth0 -w /captures/refused.pcap host 10.50.0.230
   ```

2. In the second window, use the same address with a colon and 8080. That's the **port**, a number that says which program you want. No program on this server uses that one.

   ```
   curl http://10.50.0.230:8080
   ```

   It fails right away, and that's what you want to see:

   ```
   curl: (7) Failed to connect to 10.50.0.230 port 8080 after 0 ms: Could not connect to server
   ```

3. Wait two seconds, stop the recording with `Ctrl + C`, and open `refused.pcap` in Wireshark.

**It worked if** you see only two rows: your `[SYN]`, and the answer `[RST, ACK]`. RST is a reset. The server says that nobody's on that port, so you did reach the server.

## Step 4. The connection that times out

1. In the first window, press the up arrow again. This time change two things, the file name and the address:

   ```
   tcpdump -n -i eth0 -w /captures/timeout.pcap host 10.50.0.235
   ```

2. In the second window, type this. It gives up after ten seconds. Without that part, you could be waiting for about two minutes.

   ```
   curl --connect-timeout 10 http://10.50.0.235
   ```

   Nothing happens for ten seconds, and then:

   ```
   curl: (28) Connection timed out after 10006 milliseconds
   ```

3. Stop the recording with `Ctrl + C`, and open `timeout.pcap` in Wireshark.

**It worked if** you see a `[SYN]`, and then the same one over and over, all from `10.50.0.140`. We had seven. Your computer can't know if the first one got lost, so it keeps trying, and nobody ever answers.

## What each one tells you

| What you see | What it means | Where you look first |
|---|---|---|
| A handshake | The network did its job | The program |
| `RST` right away | The server is on, and no program is listening on that port. Some firewalls send a reset too | The program on the server |
| The same `SYN` over and over | You only know that nobody answered. The address could be wrong, the machine could be off, or a firewall is dropping your packets | The address and the path |

## Clean up

Type `exit` in both windows, and then, in the lab's folder:

```
docker compose down
```

Your three recordings stay in `captures`. Keep them, because now you know what normal looks like. To remove the lab's image too, use `docker compose down --rmi all`.

## Troubleshooting

| What you see | What to do |
|---|---|
| The third one fails after about three seconds, with `Could not connect to server` or `No route to host` | You probably typed another address than `10.50.0.235`. The router sent you a note that nobody's there. On a real network that's typically what you get for an unused address. If the address is right, take the lab down and start it again |
| A file looks empty in Wireshark | You stopped the wrong window, or you connected before the recording ran. Do that step one more time |
| `0 packets captured` | The recording started too late, or you stopped it too fast. Start `tcpdump` again, wait for the `listening` line, do the step, and wait two seconds before you press `Ctrl + C` |
| `Cannot connect to the Docker daemon`, or `failed to connect to the docker API` | Docker Desktop isn't running. Open it, give it a minute, and try again |
| `no configuration file provided: not found` | You're in the wrong folder. Go to the folder that has `compose.yaml` in it |
| The container name `/staff1`, `/r1` or `/web` `is already in use` | Another lab is still running. Go to that lab's folder and run `docker compose down` |
| `Pool overlaps with other one on this address space` | The same: another lab uses these addresses. Take it down first |
| It says that something in `compose.yaml` isn't allowed | Your Docker Desktop is probably too old for this file. Update it and try again |
| The first start stops at `apt-get update` | Check your internet, turn off a VPN if you use one, and try again |
