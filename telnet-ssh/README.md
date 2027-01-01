# Lab 21: Telnet vs SSH in Wireshark: can you read the password?

You sign in to the same computer two ways, first with Telnet and then with SSH. You record both, so you can see what somebody on the network would see. These are the files and commands of the video, and
they're the same on Windows and on a Mac.

**What we tried ourselves:** every command in the steps below, with Docker Desktop on a Mac, on December 31, 2026. The clicks in Wireshark are the ones from the video, and we did those with the same lab. The version for Intel and AMD processors builds and its
programs start. We did **not** try it on a Windows computer. The lab uses a kind of network called macvlan.
[Docker's page](https://docs.docker.com/engine/network/drivers/macvlan/) says that it isn't supported in Docker Desktop. It worked in ours.

## What you need

- **Docker Desktop**, installed and running. On Windows, use [our Docker guide](../windows-docker/README.md). On a Mac, use [Lab 1](../docker-on-mac/README.md).
- **Wireshark**, the program that lets you read a recording, from <https://www.wireshark.org/download.html>.
- Internet for the first start. After that, the lab runs without it.

**Only record traffic on a network that you own, or where you have permission in writing.** This lab is yours, so here you're fine.

**Telnet** and **SSH**, Secure Shell, both let you type commands on a computer that's somewhere else. There are three computers, and the router is in the middle:

```
staff1 ------ r1 ------ server
```

| Computer | IP address | What it is |
|---|---|---|
| `staff1` | `10.50.0.140` | You sit here. You record here, and you sign in from here |
| `r1` | `10.50.0.129` and `10.50.0.225` | The router. It's already set up |
| `server` | `10.50.0.229` | The computer you sign in to |

We made up an account for this lab, and it only exists in there:

| Name | Password |
|---|---|
| `tester` | `lobby-test-only` |

## Get the files

1. Open <https://github.com/marbendill/Network-Security>, click the green **Code** button, and then **Download ZIP**.
2. Unzip it. On a Mac, double-click the file. On Windows, right-click it, choose **Extract All...**, and click **Extract**.
3. Open a terminal and go to the lab's folder. That's Terminal on a Mac, and PowerShell on Windows. `cd` means change directory.

   On a Mac:

   ```bash
   cd ~/Downloads/Network-Security-main/telnet-ssh
   ```

   On Windows:

   ```powershell
   cd "$HOME\Downloads\Network-Security-main\Network-Security-main\telnet-ssh"
   ```

4. Type `ls` to list the files.

**It worked if** you see `compose.yaml`, `Dockerfile` and `commands.txt`, and a folder called `captures`. All the commands are in
`commands.txt` too, so you can copy them. In the video, the folder has a shorter path, and there's no `Dockerfile` in it. That file tells Docker how to make the lab's computers.

## Step 1. Record a Telnet sign-in

1. Start the lab:

   ```
   docker compose up -d
   ```

   The first time, Docker makes the three computers, and that can take a few minutes. **It worked if** you see **Started** three times.

2. Start the recording on `staff1`:

   ```
   docker compose exec staff1 tcpdump -i eth0 -w /captures/telnet.pcap
   ```

   `-i eth0` picks the network card, and `-w` writes it all to a file. **It worked if** it says `listening on eth0`. Leave this window alone.

3. Open a **second** terminal, go to the same folder, and sign in with Telnet:

   ```
   docker compose exec staff1 telnet 10.50.0.229
   ```

   At `server login:` type `tester` and press **Enter**. At `Password:` type `lobby-test-only` and press **Enter**. Nothing shows up on your screen while you type the password. That's going to matter in a minute.

   **It worked if** the line starts with `tester@server`.

4. Ask which account you're using:

   ```
   whoami
   ```

   It says `tester`. Then leave:

   ```
   exit
   ```

5. Go back to the first window, wait two seconds, and press `Ctrl + C`. That's the Control key on a Mac too. Ours said `64 packets captured`, and yours can be a little different.

## Step 2. Read the password

1. On your real computer, open Wireshark, choose **File**, **Open**, and pick `telnet.pcap` in the folder `captures`.
2. Type this in the bar at the top and press **Enter**:

   ```
   telnet
   ```

3. Right-click any row, and choose **Follow**, and then **TCP Stream**. TCP is the Transmission Control Protocol, and it sends a conversation in small pieces. Follow puts them back together.

**It worked if** you can read `lobby-test-only` after the word `Password:`. The two colors tell you which side sent what.

Your login name looks strange, with every letter twice. That's because the server sends each letter back to you, so you can see what you type. It doesn't do that for the password, but you still sent it. So your screen
kept a secret, and the network didn't.

## Step 3. Record an SSH sign-in

1. Close the stream window. In the **first** terminal, start a new recording with a new name:

   ```
   docker compose exec staff1 tcpdump -i eth0 -w /captures/ssh.pcap
   ```

2. In the **second** one, sign in with SSH:

   ```
   docker compose exec staff1 ssh tester@10.50.0.229
   ```

   It stops with a question. Your fingerprint is a different one, because the server makes a new key every time the lab starts:

   ```
   The authenticity of host '10.50.0.229 (10.50.0.229)' can't be established.
   ED25519 key fingerprint is: SHA256:0RyM9k6AR5xZNpr7KeaaYRu5vg2assIAIKYIF8bfPUA
   This key is not known by any other names.
   Are you sure you want to continue connecting (yes/no/[fingerprint])?
   ```

   `staff1` has never talked to this server before. The fingerprint is a short code made from the server's own key. Don't just say yes, because you can go check it.

3. Open a **third** terminal, go to the same folder, and ask the server itself:

   ```
   docker compose exec server ssh-keygen -l -f /etc/ssh/ssh_host_ed25519_key.pub
   ```

   `-l` shows the fingerprint, and `-f` says which file:

   ```
   256 SHA256:0RyM9k6AR5xZNpr7KeaaYRu5vg2assIAIKYIF8bfPUA root@server (ED25519)
   ```

4. Compare the two codes that start with `SHA256:`. If they're the same, type `yes` in the second window. If they were different, you'd type `no`, because something else is answering.
5. Type the password, the same one as before. Nothing shows up this time either. Then type `whoami`, and then `exit`.
6. Go back to the first window, wait two seconds, and press `Ctrl + C`.

## Step 4. Look for the password again

1. Open `ssh.pcap` in Wireshark, type this in the bar at the top, and press **Enter**:

   ```
   ssh
   ```

2. Right-click a row, and choose **Follow**, and then **TCP Stream**. At the top, you can read which version each side is using, and a list of the methods it knows. A little further down, it stops making sense.
3. At the bottom of that window, there's a box that says **Find**. Type `lobby` in there, and click **Find Next**. Then try `tester`.

**It worked if** it doesn't find either one.

So what can somebody still see? They see that `10.50.0.140` talked to `10.50.0.229`, and when, and about how much. The name, the password and the commands are **encrypted**, meaning scrambled so that only the two ends can
read them.

If you ever find Telnet turned on at your place, on an old switch or a printer, now you can show somebody why it has to go.

## Clean up

In the lab's folder:

```
docker compose down
```

Your two recordings stay in `captures`. To remove the lab's image too, use `docker compose down --rmi all`.

## Troubleshooting

| What you see | What to do |
|---|---|
| The recording is empty | It has to run before you sign in. Delete the file and do that step one more time |
| `Login incorrect`, or `Permission denied, please try again` | There's a typo in the name or in the password. Type it again |
| `WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED!` | The server was made again, so it has a new key, and `staff1` still remembers the old one. In this lab, that's fine: run `docker compose down` and then `docker compose up -d`, and both start fresh. On a real server, stop and find out why |
| `0 packets captured` | The recording started too late, or you stopped it too fast. Start `tcpdump` again, wait for the `listening` line, do the step, and wait two seconds before you press `Ctrl + C` |
| `Cannot connect to the Docker daemon`, or `failed to connect to the docker API` | Docker Desktop isn't running. Open it, give it a minute, and try again |
| `no configuration file provided: not found` | You're in the wrong folder. Go to the folder that has `compose.yaml` in it |
| The container name `/staff1`, `/r1` or `/server` `is already in use` | Another lab is still running. Go to that lab's folder and run `docker compose down` |
| `Pool overlaps with other one on this address space` | The same: another lab uses these addresses. Take it down first |
| It says that something in `compose.yaml` isn't allowed | Your Docker Desktop is probably too old for this file. Update it and try again |
| The first start stops at `apt-get update` | Check your internet, turn off a VPN if you use one, and try again |
