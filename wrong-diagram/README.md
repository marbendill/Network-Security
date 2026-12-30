# Lab 11: Find the mistake in a network diagram

You get a diagram of a small network, and one address on it is wrong. You find out which one, and you prove it. These are the files and
commands of the video, and they're the same on Windows and on a Mac.

**What we tried ourselves:** every `docker` command below, with Docker Desktop on a Mac, on December 30, 2026. The version for Intel and AMD
processors builds and its programs start. We did **not** try it on a Windows computer.

**Start with the diagram: [diagram.pdf](diagram.pdf).** Print it, or open it next to your terminal.

## What you need

- **Docker Desktop**, installed and running. On Windows, use [our Docker guide](../windows-docker/README.md). On a Mac, use [Lab 1](../docker-on-mac/README.md).
- Internet for the first start. After that, the lab runs without it.

## Get the files

1. Open <https://github.com/marbendill/Network-Security>, click the green **Code** button, and then **Download ZIP**.
2. Unzip it. On a Mac, double-click the file. On Windows, right-click it, choose **Extract All...**, and click **Extract**.
3. Open a terminal and go to the lab's folder. That's Terminal on a Mac, and PowerShell on Windows. `cd` means change directory.

   On a Mac:

   ```bash
   cd ~/Downloads/Network-Security-main/wrong-diagram
   ```

   On Windows:

   ```powershell
   cd "$HOME\Downloads\Network-Security-main\Network-Security-main\wrong-diagram"
   ```

4. Type `ls` to list the files.

**It worked if** you see `compose.yaml` and `Dockerfile`, and `diagram.pdf`. In the video, the folder has a shorter path, and there's no `Dockerfile` in it.
That file tells Docker how to make the lab's computers, so you don't need anything else.

**Don't open `compose.yaml` yet.** The real addresses are in there.

## Start the lab

```
docker compose up -d
```

The first time, Docker makes the four computers, and that can take a few minutes. **It worked if** you see **Started** four times.

## Ping every address on the diagram

```
docker compose exec scanner ping -c 2 10.10.1.20
docker compose exec scanner ping -c 2 10.10.1.40
docker compose exec scanner ping -c 2 10.10.1.50
```

Two replies and `0% packet loss` mean that somebody's home at that address. `100% packet loss` means nobody answered. If you see
`Destination Host Unreachable`, look at the address in front of it: that's the scanner itself, telling you it couldn't find anybody.

## Ask each device for its real address

```
docker compose exec printer ip address
docker compose exec scanner ip address
docker compose exec boxoffice ip address
docker compose exec web ip address
```

Look for the part that starts with `eth0`, and in there for the line that starts with `inet`.

**You see a lot more than in the video?** That's normal with Docker Desktop. Skip `lo`, and skip everything that says `state DOWN`.

## Prove it, and fix the diagram

Ping the address that you found, cross out the wrong one, write down the correct one, and change the date.

<details>
<summary><b>Check your answer. Open this last.</b></summary>

The printer is the wrong one. The diagram says `10.10.1.50`, and the printer says `10.10.1.30`. This proves it:

```
docker compose exec scanner ping -c 2 10.10.1.30
```

You get two replies, so the printer was fine the whole time. The other three addresses match the diagram.

</details>

## Clean up

```
docker compose down
```

To remove the lab's image too, use `docker compose down --rmi all`.

## Troubleshooting

| What you see | What to do |
|---|---|
| `Cannot connect to the Docker daemon`, or `failed to connect to the docker API` | Docker Desktop isn't running. Open it, give it a minute, and try again |
| `no configuration file provided: not found` | You're in the wrong folder. Go to the folder that has `compose.yaml` in it |
| `The container name "/scanner" is already in use` | Another lab is still running. Go to that lab's folder and run `docker compose down` |
| `Pool overlaps with other one on this address space` | The same: another lab uses these addresses. Take it down first |
| The first start stops at `apt-get update` | Check your internet, turn off a VPN if you use one, and try again |
| None of them answer | The lab probably isn't running. Type `docker compose ps`. You should see all four names. If not, run `docker compose up -d` again |
| Something answers at `10.10.1.1` | That's Docker. It takes one address in the network for itself |
