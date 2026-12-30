# Docker on Windows, and your first network

In this guide you install Docker Desktop on a Windows computer and run your first container. Then you start two small
computers, ask one if it can reach the other, and see what it looks like when nobody answers.

It replaces **Lab 1** and **Lab 2** of the videos, which are recorded on a Mac.

**Time:** about an hour the first time, mostly waiting.

You don't need to know Docker or the command line. Do the steps in order. Every step says what you should see when it
worked. If you see something else, go to [Troubleshooting](#troubleshooting) before you go on.

**What we tried ourselves:** the two computers of steps 6 to 10, with Docker Desktop on a Mac, in the version for Intel and
AMD processors and the one for ARM, on December 30, 2026. We did **not** try the steps on a Windows computer. The Windows steps
follow Docker's and Microsoft's own guides, read the same day and linked [at the end](#where-these-steps-come-from). A button
may have a slightly different name on your screen.

## Contents

- [What you need](#what-you-need)
- [What goes where](#what-goes-where)
- [Step 1. Check that virtualization is on](#step-1-check-that-virtualization-is-on)
- [Step 2. Install WSL](#step-2-install-wsl)
- [Step 3. Install Docker Desktop](#step-3-install-docker-desktop)
- [Step 4. Run your first container](#step-4-run-your-first-container)
- [Step 5. Download the lab files](#step-5-download-the-lab-files)
- [Step 6. Build the lab](#step-6-build-the-lab)
- [Step 7. Start both computers](#step-7-start-both-computers)
- [Step 8. Go inside the scanner](#step-8-go-inside-the-scanner)
- [Step 9. Are you there?](#step-9-are-you-there)
- [Step 10. Switch one off](#step-10-switch-one-off)
- [Clean up](#clean-up)
- [Troubleshooting](#troubleshooting)
- [Removing everything](#removing-everything)
- [Where these steps come from](#where-these-steps-come-from)

## What you need

- 64-bit Windows 11, version 23H2 or newer, or Windows 10, version 22H2. To check, click **Start**, type `winver` and press **Enter**.
- 8 GB of memory or more.
- An administrator's password for step 2.
- Internet. The lab itself runs without it, but the downloads don't.

**Do you have Windows Home?** Docker's list of supported versions names Pro, Enterprise and Education. The same page says that
Home can run Linux containers, and that's the only kind this lab uses.

**Does it cost anything?** Docker Desktop is free for personal use, for education, and for small businesses. Bigger companies and
government entities need a paid subscription for work.

## What goes where

A **container** is a small sealed box that runs one program, or acts like a little computer inside yours. This is what you build:

```
Your Windows computer
  └─ WSL 2, a small Linux that Windows runs for you
       └─ Docker Desktop
            └─ your containers
```

**WSL** stands for Windows Subsystem for Linux. Docker uses it to run containers.

## Step 1. Check that virtualization is on

WSL 2 works like a small computer inside your computer. Your processor has a feature for that, called **virtualization**, and it has to be on.

1. Press `Ctrl + Shift + Esc`. Task Manager opens.
2. Click **Performance**, then **CPU**.
3. Look for the word **Virtualization**.

**It worked if** it says **Enabled**. On a lot of computers it already does. Go to step 2.

<details>
<summary><b>It says Disabled? Open this.</b></summary>

You turn it on in the UEFI, the small program that starts before Windows. A lot of people still call it the BIOS.

1. First, find your **BitLocker recovery key**: sign in at <https://aka.ms/myrecoverykey> and write the key down, if there is one.
   Windows can ask for it after a change in the UEFI.
2. Look up your computer's model on [Microsoft's page about virtualization](https://support.microsoft.com/en-us/windows/experience/enable-virtualization-on-windows),
   on your phone or another computer. It links to the instructions of the big brands.
3. Save your work. Open **Settings**, **System**, **Recovery**. Next to **Advanced startup**, click **Restart now**.
   (On Windows 10, Recovery is under **Update & Security**.)
4. Choose **Troubleshoot**, **Advanced options**, **UEFI Settings**, **Restart**.
5. Every brand's screen looks different. Look for **virtualization**, **Intel VT-x**, **AMD-V** or **SVM**. Turn it on, save, and restart.

**Don't change anything else in there.** A wrong setting can keep Windows from starting.

Then check Task Manager again.

</details>

## Step 2. Install WSL

1. Click **Start** and type `PowerShell`. Right-click **Windows PowerShell**, choose **Run as administrator**, and click **Yes**.
   PowerShell is a terminal, a window where you type commands.
2. Type this and press **Enter**:

   ```powershell
   wsl --install --no-distribution
   ```

   `--no-distribution` means that you only get the part Docker needs, without an extra Linux system.
3. **Did you have WSL already?** Then get the newest version instead:

   ```powershell
   wsl --update
   ```

4. Restart your computer, even if nothing asks you to.
5. Open PowerShell again, a normal one this time, and type:

   ```powershell
   wsl --version
   ```

**It worked if** the first line shows a WSL version of **2.1.5** or higher.

## Step 3. Install Docker Desktop

1. Find out which processor you have: click **Start**, type `About your PC`, press **Enter**, and read the line **System type**.
   It says **x64-based processor** (most computers) or **ARM-based processor**.
2. Open <https://docs.docker.com/desktop/setup/install/windows-install/> and click the download for your processor: **x86_64** for x64, or
   **Arm (Early Access)** for ARM. Early access means that Docker is still testing it.
3. Open your **Downloads** folder and double-click **Docker Desktop Installer**.
4. It asks how to install. Leave **per-user** selected. Docker recommends that one, and it doesn't need an administrator.
5. If it asks what to run on, choose **WSL 2**.
6. When it's finished, click **Close**.
7. Docker doesn't start on its own. Click **Start**, type `Docker Desktop` and press **Enter**.
8. Read the agreement and click **Accept** if you agree. You can skip signing in and skip any survey.

**It worked if** the bottom left corner of the Docker Desktop window says **Engine running**. The first start can take a few minutes.

## Step 4. Run your first container

1. Open a **new** PowerShell window. One from before the installation doesn't know the word `docker` yet.
2. Type:

   ```powershell
   docker run hello-world
   ```

An **image** is the package a container starts from. You don't have this one yet, so Docker downloads it first.

**It worked if** you see these two lines:

```
Hello from Docker!
This message shows that your installation appears to be working correctly.
```

That's the end of Lab 1. You have Docker, and it ran a container.

## Step 5. Download the lab files

1. Open <https://github.com/marbendill/Network-Security>, click the green **Code** button, and then **Download ZIP**.
2. Open your **Downloads** folder, right-click **Network-Security-main.zip**, choose **Extract All...**, and click **Extract**.
3. A folder called `Network-Security-main` opens. There's a folder with the same name inside it, and the lab is in there, in `two-computers`.
4. In PowerShell, go to the lab's folder. `cd` means change directory:

   ```powershell
   cd "$HOME\Downloads\Network-Security-main\Network-Security-main\two-computers"
   ```

5. Type `dir` to list the files.

**It worked if** you see `compose.yaml` and `Dockerfile`.

**An error that it can't find the path?** Your folder is somewhere else. In File Explorer, open the folder `two-computers`, right-click an empty
spot in it, and choose **Open in Terminal**.

## Step 6. Build the lab

These are your two computers. One is the ticket scanner at the door of a small music venue, the other one is in the box office:

| Computer | IP address |
|---|---|
| `scanner` | `10.10.1.10` |
| `boxoffice` | `10.10.1.20` |

An **IP address** is the number other computers use to reach it. The two are on their own network, `10.10.1.0/24`, with no way to your
home network or the internet. Docker takes one address on it for itself, `10.10.1.1`.

Type:

```powershell
docker compose build
```

Compose is the part of Docker that handles several containers together. Build makes the image that both computers start from. It downloads
a lot, so give it a few minutes. You only do it once.

**It worked if** the last lines say `Image two-computers Built`.

## Step 7. Start both computers

```powershell
docker compose up -d
```

`up` starts everything in the file, and `-d` means in the background. Now check that they're running:

```powershell
docker compose ps
```

**It worked if** you see two names, `boxoffice` and `scanner`, with **Up** in the column **STATUS** for both.

## Step 8. Go inside the scanner

```powershell
docker compose exec scanner bash
```

`exec` means run something in there, and `bash` is the program that takes your commands. The start of the line changes to
`root@scanner:/#`. **From here on, everything you type runs on the scanner, not on your Windows computer.**

What's the address of this computer? Type:

```bash
ip address
```

You get a long list. Skip the part called `lo`, that's the computer talking to itself, and skip everything that says `state DOWN`. Look for the part that starts with `eth0`:

```
eth0@if363: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP group default
    link/ether 8e:1b:f0:d6:b2:52 brd ff:ff:ff:ff:ff:ff link-netnsid 0
    inet 10.10.1.10/24 brd 10.10.1.255 scope global eth0
```

**It worked if** you see `10.10.1.10` after the word `inet`. The number after `eth0@if` and the line `link/ether` are different on your computer.

## Step 9. Are you there?

`ping` sends a small message to another computer and asks it to send one back. `-c 4` means: ask four times, then stop.

```bash
ping -c 4 10.10.1.20
```

**It worked if** four lines start with `64 bytes from 10.10.1.20`, and the line near the bottom says:

```
4 packets transmitted, 4 received, 0% packet loss
```

The `time=` at the end of each line is how long the round trip took.

## Step 10. Switch one off

1. Leave this window open. Open a **second** PowerShell window, go to the same folder (step 5, number 4), and type:

   ```powershell
   docker compose stop boxoffice
   ```

2. Go back to the first window, the scanner. Press the **up arrow** to get your last command back, and press **Enter**.

This time nobody answers:

```
4 packets transmitted, 0 received, 100% packet loss
```

You might also see `Destination Host Unreachable`. It looks like an answer, so read the address in front of it: that's the scanner itself,
telling you that it couldn't find anybody.

Silence doesn't tell you **why**. A computer can be off, have a different address, or be told not to answer. Ping only tells you that nothing came back.

3. In the second window, bring it back:

   ```powershell
   docker compose start boxoffice
   ```

4. Ask one more time from the scanner.

**It worked if** you have four answers again.

## Clean up

1. In the scanner's window, type `exit`. You're back on Windows.
2. Remove both computers and their network:

   ```powershell
   docker compose down
   ```

3. Quit Docker Desktop when you don't need it: right-click the whale next to the clock and choose **Quit Docker Desktop**. Your computer gets that memory back.

The image stays, so next time you skip step 6. And if you break something in there, take it down, bring it up again, and you have two new computers.

## Troubleshooting

| What you see | What to do |
|---|---|
| Docker says it can't start, or that there's a problem with WSL or virtualization | Do [step 1](#step-1-check-that-virtualization-is-on) again. Then run `wsl --update` in an administrator PowerShell, and restart the computer |
| `docker` is not recognized as the name of a cmdlet | Start Docker Desktop, then open a **new** PowerShell window |
| `failed to connect to the docker API`, `Cannot connect to the Docker daemon`, or an error with `dockerDesktopLinuxEngine` | Docker Desktop isn't running. Start it, wait until it says **Engine running**, and try again |
| `no configuration file provided: not found` | You're in the wrong folder. Go to the folder that has `compose.yaml` in it ([step 5](#step-5-download-the-lab-files)) |
| `The container name "/scanner" is already in use` | You have an old one. Run `docker rm -f scanner boxoffice`, then do [step 7](#step-7-start-both-computers) again. This deletes the containers with those two names |
| `Pool overlaps with other one on this address space` | Another Docker lab uses the same addresses. Go to that lab's folder, run `docker compose down`, and try again |
| `ip` or `ping -c` gives an error about the command | You're probably on Windows, not in the scanner. The line has to start with `root@scanner`. Do [step 8](#step-8-go-inside-the-scanner) again |
| The build stops at `apt-get update` | Check your internet, turn off a VPN if you use one, and run `docker compose build` again |

## Removing everything

1. In the lab's folder, remove the containers, the network and the lab's image:

   ```powershell
   docker compose down --rmi all
   ```

2. Remove the first container's image: `docker rmi -f hello-world`
3. Delete the folder `Network-Security-main` and the ZIP file from **Downloads**.
4. Don't need Docker anymore? Uninstall **Docker Desktop** in **Settings**, **Apps**, like any other app. That also deletes every image and container you have.

## Where these steps come from

Read on December 30, 2026. If a screen looks different from this guide, the maker's page is right.

| What | Maker's page |
|---|---|
| Docker Desktop | [Install Docker Desktop on Windows](https://docs.docker.com/desktop/setup/install/windows-install/) |
| Docker Compose | [Docker Compose](https://docs.docker.com/compose/) |
| WSL | [Install WSL](https://learn.microsoft.com/en-us/windows/wsl/install), [basic commands](https://learn.microsoft.com/en-us/windows/wsl/basic-commands) |
| Virtualization | [Enable virtualization on Windows](https://support.microsoft.com/en-us/windows/experience/enable-virtualization-on-windows) |
| The first container | [hello-world](https://hub.docker.com/_/hello-world) |

**Next:** [Kali Linux in VMware Workstation Pro](../windows-vmware-workstation/README.md)
