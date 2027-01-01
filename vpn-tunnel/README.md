# Lab 23: Build a WireGuard VPN tunnel and look inside it

Two locations have nothing but the internet between them. You build a protected tunnel, and then you look at the same four pings from the outside and from the inside. These are the files and commands of the
video, and they're the same on Windows and on a Mac.

**What we tried ourselves:** every command in the steps below, with Docker Desktop on a Mac, on December 31, 2026. The clicks in Wireshark are the ones from the video, and we did those with the same lab. The version for Intel and AMD processors builds and its
programs start. We did **not** try it on a Windows computer. The lab uses a kind of network called macvlan.
[Docker's page](https://docs.docker.com/engine/network/drivers/macvlan/) says that it isn't supported in Docker Desktop. It worked in ours.

## What you need

- **Docker Desktop**, installed and running. On Windows, use [our Docker guide](../windows-docker/README.md). On a Mac, use [Lab 1](../docker-on-mac/README.md).
- **Wireshark**, the program that lets you read a recording, from <https://www.wireshark.org/download.html>.
- Internet for the first start. After that, the lab runs without it.

**Only record traffic on a network that you own, or where you have permission in writing.** This lab is yours, so here you're fine.

A tunnel like this is called a **VPN**, a virtual private network. Every packet gets encrypted, meaning scrambled, and travels inside another packet. The tool is **WireGuard**, and it's free. Ghost Lobby, a made-up
music venue, has two locations, and each one has two addresses:

| Computer | On the internet side | Inside the tunnel |
|---|---|---|
| `shop1` | `203.0.113.10` | `10.50.0.249` |
| `shop2` | `203.0.113.20` | `10.50.0.250` |

Remember those two pairs, because that's how you tell inside from outside. The internet in this lab is made up, and it's cut off from the real one.

## Get the files

1. Open <https://github.com/marbendill/Network-Security>, click the green **Code** button, and then **Download ZIP**.
2. Unzip it. On a Mac, double-click the file. On Windows, right-click it, choose **Extract All...**, and click **Extract**.
3. Open a terminal and go to the lab's folder. That's Terminal on a Mac, and PowerShell on Windows. `cd` means change directory.

   On a Mac:

   ```bash
   cd ~/Downloads/Network-Security-main/vpn-tunnel
   ```

   On Windows:

   ```powershell
   cd "$HOME\Downloads\Network-Security-main\Network-Security-main\vpn-tunnel"
   ```

4. Type `ls` to list the files.

**It worked if** you see `compose.yaml` and `Dockerfile`, and the folders `captures` and `exchange`. In the video, the folder has a shorter path, and there's no `Dockerfile` in it.
That file tells Docker how to make the lab's computers, so you don't need anything else.

## Step 1. Make the keys

1. Start the lab:

   ```
   docker compose up -d
   ```

   The first time, Docker makes the two computers, and that can take a few minutes. **It worked if** you see **Started** for `shop1` and `shop2`.

2. Go inside `shop1`:

   ```
   docker compose exec shop1 bash
   ```

   **It worked if** the line starts with `root@shop1`.

3. Type this first, so nobody else on this computer can read the files you make next:

   ```
   umask 077
   ```

4. Make both keys with one line:

   ```
   wg genkey | tee private.key | wg pubkey > public.key
   ```

   - `wg genkey` makes a **private key**. That one stays home.
   - `tee` saves it in a file, and also passes it on.
   - `wg pubkey` calculates your **public key** from it, and that lands in the second file. That one goes to the other side.

5. It doesn't say anything, so look if they're there:

   ```
   ls
   ```

   **It worked if** you see `private.key` and `public.key`.

6. Open a **second** terminal, go to the same folder, and go inside the other location:

   ```
   docker compose exec shop2 bash
   ```

   Then do steps 3 to 5 there too, so the `umask` line, the line with the keys, and `ls`.

## Step 2. Swap only the public ones

The two computers share one folder, called `exchange`. Only the public keys go in there. A private key never leaves the computer it was made on.

On `shop1`:

```
cp public.key /exchange/shop1.pub
```

On `shop2`:

```
cp public.key /exchange/shop2.pub
```

## Step 3. Put the keys in the settings

1. On `shop1`, print the two keys you need:

   ```
   cat private.key /exchange/shop2.pub
   ```

   You get two lines of 44 characters. The **first** one is your own private key, and the **second** one is the public key from `shop2`. These are lab keys, so it's fine that you see them here. Don't use them for anything else.

2. Open the settings file with `nano`, a small text editor:

   ```
   nano /etc/wireguard/wg0.conf
   ```

   ```
   [Interface]
   Address = 10.50.0.249/30
   ListenPort = 51820
   PrivateKey = PASTE-MY-PRIVATE-KEY

   [Peer]
   PublicKey = PASTE-THEIR-PUBLIC-KEY
   Endpoint = 203.0.113.20:51820
   AllowedIPs = 10.50.0.250/32
   ```

   `Interface` is this side, and `Peer` is the other side. `Endpoint` is where the other side lives on the internet, and `AllowedIPs` says which addresses may come out of this tunnel.

3. Go to the line `PrivateKey` with the arrow keys, delete `PASTE-MY-PRIVATE-KEY`, and paste the first key there.
4. Go to the line `PublicKey`, delete `PASTE-THEIR-PUBLIC-KEY`, and paste the second key.
5. Press `Ctrl + O` and **Enter** to save, and `Ctrl + X` to leave. That's the Control key on a Mac too.
6. Now do the same on `shop2`, with its own private key and the public key from `shop1`:

   ```
   cat private.key /exchange/shop1.pub
   ```

   ```
   nano /etc/wireguard/wg0.conf
   ```

## Step 4. Start the tunnel

1. Type this on **both** sides:

   ```
   wg-quick up wg0
   ```

   It reads the settings file, and makes a new network connection called `wg0`. That's your end of the tunnel. **It worked if** you see four lines, and the last one on `shop1` and on `shop2` is:

   ```
   [#] ip link set mtu 1420 up dev wg0
   ```

2. On `shop1`, ping the other side with its inside address. `-c 4` sends four of them:

   ```
   ping -c 4 10.50.0.250
   ```

   **It worked if** it says `4 packets transmitted, 4 received, 0% packet loss`.

3. Look at the tunnel:

   ```
   wg show
   ```

   **It worked if** there's a line that starts with `latest handshake`. That means the two sides have checked each other's keys.

## Step 5. Record the outside and the inside

1. Open a **third** terminal, go to the same folder, and go inside `shop1` again:

   ```
   docker compose exec shop1 bash
   ```

   Record the outside. `eth0` is the internet side:

   ```
   tcpdump -i eth0 -w /captures/outside.pcap
   ```

2. Open a **fourth** terminal, go to the same folder, and go inside `shop1` there too:

   ```
   docker compose exec shop1 bash
   ```

   Record the inside. `wg0` is the tunnel:

   ```
   tcpdump -i wg0 -w /captures/inside.pcap
   ```

   **It worked if** the two windows say `listening on eth0` and `listening on wg0`.

3. In the first window, send the same four pings again:

   ```
   ping -c 4 10.50.0.250
   ```

4. Wait two seconds, and press `Ctrl + C` in the third and the fourth window.

## Step 6. Look at both

1. On your real computer, open Wireshark, choose **File**, **Open**, and pick `outside.pcap` in the folder `captures`. The protocol is WireGuard, and the addresses are the two internet ones. You may have two rows
   with ARP too, where the two locations ask for each other's hardware address.
2. Click a row that says **Transport Data**, and open the line **WireGuard Protocol**. There's a part called **Encrypted Packet**, and that's just noise. You're not going to find the word ping in there.
3. Now open `inside.pcap`. Here it says ICMP, the Internet Control Message Protocol, and that's what ping uses. The addresses are `10.50.0.249` and `10.50.0.250`.
4. Compare the column **Length**. In ours, a ping is 84 bytes on the inside and 170 on the outside. Each outside packet has the whole inside packet in it, plus the wrapping.

**It worked if** you can read the pings on the inside and not on the outside. So you can read them at both ends, but nobody in between can.

## Clean up

Type `exit` in all four windows, and then, in the lab's folder:

```
docker compose down
```

That removes both locations and their private keys. Your two recordings stay in `captures`, and the two public keys stay in `exchange`. You can delete those. To remove the lab's image too, use `docker compose down --rmi all`.

## Troubleshooting

| What you see | What to do |
|---|---|
| The ping gets no answer, and `wg show` has no `latest handshake` | It's probably the keys. Did you paste your own public key where the other side's goes? Fix it in `nano`, type `wg-quick down wg0`, and then `wg-quick up wg0` |
| `Key is not the correct length or format` | A part of the key is missing, or the `PASTE` words are still there. A key has 44 characters, and the last one is `=` |
| ``wg-quick: `wg0' already exists`` | The tunnel is up already. Type `wg-quick down wg0` first |
| `wg-quick` says that there's no WireGuard in your kernel | See the next part |
| `0 packets captured` | The recording started too late, or you stopped it too fast. Start `tcpdump` again, wait for the `listening` line, do the step, and wait two seconds before you press `Ctrl + C` |
| `Cannot connect to the Docker daemon`, or `failed to connect to the docker API` | Docker Desktop isn't running. Open it, give it a minute, and try again |
| `no configuration file provided: not found` | You're in the wrong folder. Go to the folder that has `compose.yaml` in it |
| The container name `/shop1` or `/shop2` `is already in use` | Another lab is still running. Go to that lab's folder and run `docker compose down` |
| `Pool overlaps with other one on this address space` | The same: another lab uses these addresses. Take it down first |
| It says that something in `compose.yaml` isn't allowed | Your Docker Desktop is probably too old for this file. Update it and try again |
| The first start stops at `apt-get update` | Check your internet, turn off a VPN if you use one, and try again |

## If your Docker has no WireGuard built in

Ours had it, so you probably don't need this. There's a second version called `wireguard-go`, and it's already in the lab. In the video I say that `wg-quick` switches to it by itself. We haven't seen that happen, because ours
never needed it. What we did try is to start it by hand, and the ping went through.

Type this on `shop1`, after step 3:

```
wireguard-go wg0
wg setconf wg0 <(wg-quick strip wg0)
ip address add 10.50.0.249/30 dev wg0
ip link set mtu 1420 up dev wg0
```

And on `shop2`, the same with its own address:

```
wireguard-go wg0
wg setconf wg0 <(wg-quick strip wg0)
ip address add 10.50.0.250/30 dev wg0
ip link set mtu 1420 up dev wg0
```

Then go on with the ping in step 4. If your Docker does have WireGuard, `wireguard-go` prints a box that says you don't need it, and it still works.
