# Lab 4: Docker on Ubuntu Linux in a Parallels VM

The commands of the video, in order. **Type all of them inside Ubuntu, not on your Mac.**

No Parallels, or no Apple silicon? You don't need this lab. Use Docker Desktop: [on a Mac](../docker-on-mac/README.md) or [on Windows](../windows-docker/README.md).

## Sign in

Did Ubuntu never ask you to choose a new password? Then do that first:

```bash
passwd
```

## Install Docker

```bash
sudo apt update
sudo apt install docker.io docker-compose-v2
```

`sudo` runs one command as the administrator, and it asks for your password. You may see nothing while you type it. If it asks you to continue, type `Y`.

These are Ubuntu's own packages. Docker has newer ones, but [don't mix the two](https://docs.docker.com/engine/install/ubuntu/).

## Is it running?

```bash
systemctl status docker
docker compose version
```

**It worked if** the first one says `active (running)`, and the second one shows a version number. Press `Q` if you don't get your prompt back.

## Run your first container

```bash
sudo docker run hello-world
```

**It worked if** you see `Hello from Docker!`

## If yours looks different

| What you see | What to do |
|---|---|
| `permission denied` | You left out `sudo`. Put it in front and run it again |
| `Cannot connect to the Docker daemon` | Run `sudo systemctl start docker`, then check the status one more time |

You're going to see people add themselves to the `docker` group, so they don't need `sudo`. Anybody in that group is
[as powerful as the administrator](https://docs.docker.com/engine/install/linux-postinstall/), so we keep `sudo`.

## Clean up

```bash
sudo docker ps -a
sudo docker container prune
sudo docker image rm hello-world
sudo poweroff
```

**Careful with the second one:** it removes **every** stopped container. That's fine in a new machine, where they're all yours.

## The other labs in this Ubuntu

Put `sudo` in front of their `docker` commands. For example: `sudo docker compose up -d`
