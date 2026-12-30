# Lab 2: Connect two computers with Docker

You start two small computers, and one asks the other: are you there? Then you switch one off and see what silence looks like. These are the
files and commands of the video. On Windows, [our Docker guide](../windows-docker/README.md) has the same lab with more explanation, from step 5 on.

**What we tried ourselves:** every `docker` command below, with Docker Desktop on a Mac, on December 30, 2026. The version for Intel and AMD
processors builds and its programs start. We did **not** try it on a Windows computer.

## What you need

- **Docker Desktop**, installed and running. On a Mac, use [Lab 1](../docker-on-mac/README.md). On Windows, use [our Docker guide](../windows-docker/README.md).
- Internet for the first start. After that, the lab runs without it.

| Computer | IP address |
|---|---|
| `scanner`, the ticket scanner at the door | `10.10.1.10` |
| `boxoffice`, the computer in the box office | `10.10.1.20` |

An **IP address** is the number other computers use to reach it. Docker takes one address on the network for itself, `10.10.1.1`.

## Get the files

1. Open <https://github.com/marbendill/Network-Security>, click the green **Code** button, and then **Download ZIP**.
2. Unzip it. On a Mac, double-click the file. On Windows, right-click it, choose **Extract All...**, and click **Extract**.
3. Open a terminal and go to the lab's folder. That's Terminal on a Mac, and PowerShell on Windows. `cd` means change directory.

   On a Mac:

   ```bash
   cd ~/Downloads/Network-Security-main/two-computers
   ```

   On Windows:

   ```powershell
   cd "$HOME\Downloads\Network-Security-main\Network-Security-main\two-computers"
   ```

4. Type `ls` to list the files.

**It worked if** you see `compose.yaml` and `Dockerfile`. In the video, the folder has a shorter path.

## Step 1. Build the image

```
docker compose build
```

The image is the package that both computers start from. This downloads a lot, so it can take several minutes. You only do it once.

**It worked if** the last lines say `Image two-computers Built`.

## Step 2. Start both computers

```
docker compose up -d
docker compose ps
```

`-d` means in the background. **It worked if** the list has two names, `scanner` and `boxoffice`, and the word `Up` next to both.

## Step 3. Go inside the scanner

```
docker compose exec scanner bash
```

**It worked if** the start of the line changed to `root@scanner:/#`. From here on, everything you type runs on the scanner, and your own computer is outside.

```
ip address
```

Skip `lo`, that's the computer talking to itself. Look for the part that starts with `eth0`, and in there for the word `inet`.
**It worked if** it says `10.10.1.10`.

**You see a lot more than in the video?** That's normal with Docker Desktop. Skip everything that says `state DOWN`.

## Step 4. Are you there?

```
ping -c 4 10.10.1.20
```

`-c 4` means ask four times, and then stop. Every line that starts with `64 bytes from 10.10.1.20` is an answer, and the time at the end is how
long the round trip took.

**It worked if** the end says `4 packets transmitted, 4 received, 0% packet loss`.

## Step 5. Switch one off

1. Leave this window open. Open a **second** terminal, go to the same folder, and type:

   ```
   docker compose stop boxoffice
   ```

2. Go back to the scanner, press the up arrow to get your last command back, and press **Enter**.

   **It worked if** the end says `4 packets transmitted, 0 received`. The scanner is fine, and so is the network, but there's nobody at the other end.

3. In the second window, bring it back:

   ```
   docker compose start boxoffice
   ```

4. Ping one more time from the scanner. **It worked if** you see four answers again.

While it's off, you might also see lines like this one:

```
From 10.10.1.10 icmp_seq=1 Destination Host Unreachable
```

It looks like an answer, so read the address in front of it. That's the scanner itself, telling you it couldn't find anybody.

Silence doesn't tell you why. A computer can be off, have a different address, or be told not to answer.

## Clean up

In the scanner's window, leave the scanner, and then remove both computers and their network:

```
exit
docker compose down
```

The image stays, so the next time you skip the build. To remove it too, use `docker compose down --rmi all`.

If you break something in there, take it down and bring it up again. You get two new computers.

## Troubleshooting

| What you see | What to do |
|---|---|
| `Cannot connect to the Docker daemon`, or `failed to connect to the docker API` | Docker Desktop isn't running. Open it, give it a minute, and try again |
| `no configuration file provided: not found` | You're in the wrong folder. Go to the folder that has `compose.yaml` in it |
| `The container name "/scanner" is already in use` | Another lab is still running. Go to that lab's folder and run `docker compose down` |
| `Pool overlaps with other one on this address space` | The same: another lab uses these addresses. Take it down first |
| The build stops at `apt-get update` | Check your internet, turn off a VPN if you use one, and try again |
