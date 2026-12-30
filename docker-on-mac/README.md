# Lab 1: Docker Desktop on a Mac

The commands and links of the video. Are you on Windows? Use [our Docker guide for Windows](../windows-docker/README.md).

## Before you install

1. Click the Apple logo, top left, and then **About This Mac**.
2. A line that says **Chip** means Apple silicon. **Processor**, with the name Intel, means an Intel Mac.
3. Download the one that matches from Docker's page: <https://docs.docker.com/desktop/setup/install/mac-install/>. It also says which versions of macOS work.
4. Open `Docker.dmg`, drag Docker onto **Applications**, and start it from there.

## The command

Open Terminal (Command and space bar, type `Terminal`, press Return), and type:

```bash
docker run hello-world
```

**It worked if** you see these two lines:

```
Hello from Docker!
This message shows that your installation appears to be working correctly.
```

In the text under it, the word in parentheses has `arm` in it on Apple silicon, and `amd64` on an Intel Mac.

## If yours looks different

| What you see | What to do |
|---|---|
| Docker won't open at all | You may have the wrong download. Check **About This Mac** again |
| Your Mac blocks it | **System Settings**, **Privacy & Security**, scroll down, **Open Anyway**. Only do that if you're sure where the file came from. [Apple's page about it](https://support.apple.com/en-us/102445) |
| It says Docker is damaged | Close your terminals, move Docker to the Trash, empty the Trash, and copy it from `Docker.dmg` again. [Docker's page about it](https://docs.docker.com/desktop/troubleshoot-and-support/troubleshoot/topics/) |
| `command not found: docker` | Start Docker Desktop, wait until it's running, and open a **new** terminal window |

Quit Docker Desktop when you don't need it, so your Mac gets that memory back.
