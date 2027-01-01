# Lab 22: HTTP vs HTTPS: find a password in Wireshark, then hide it

You catch a password in the traffic of a sign-in form. Then you turn on HTTPS, send it again, and it's gone. These are the files and commands of the video, and they're the same on Windows and on a Mac.

**What we tried ourselves:** every command in the steps below, with Docker Desktop on a Mac, on December 31, 2026. The clicks in Wireshark are the ones from the video, and we did those with the same lab. The version for Intel and AMD processors builds and its
programs start. We did **not** try it on a Windows computer. The lab uses a kind of network called macvlan.
[Docker's page](https://docs.docker.com/engine/network/drivers/macvlan/) says that it isn't supported in Docker Desktop. It worked in ours.

## What you need

- **Docker Desktop**, installed and running. On Windows, use [our Docker guide](../windows-docker/README.md). On a Mac, use [Lab 1](../docker-on-mac/README.md).
- **Wireshark**, the program that lets you read a recording, from <https://www.wireshark.org/download.html>.
- Internet for the first start. After that, the lab runs without it.

**Only record traffic on a network that you own, or where you have permission in writing.** This lab is yours, so here you're fine.

**HTTP**, the hypertext transfer protocol, is what browsers use to ask for pages. **HTTPS** is the secure version, so only the two ends can read it. There are three computers:

```
fan1 ------ router ------ web
```

| Computer | IP address | What it is |
|---|---|---|
| `fan1` | `10.50.0.10` | A fan's computer |
| `router` | `10.50.0.1` and `10.50.0.225` | The router in the middle. You record here |
| `web` | `10.50.0.230` | The web server, `tickets.ghostlobby.test`. That's the ticket page of Ghost Lobby, a made-up music venue |

The name `fan1` and the password `seahorse-test` are made up for this lab. Never try this with a password that you really use.

## Get the files

1. Open <https://github.com/marbendill/Network-Security>, click the green **Code** button, and then **Download ZIP**.
2. Unzip it. On a Mac, double-click the file. On Windows, right-click it, choose **Extract All...**, and click **Extract**.
3. Open a terminal and go to the lab's folder. That's Terminal on a Mac, and PowerShell on Windows. `cd` means change directory.

   On a Mac:

   ```bash
   cd ~/Downloads/Network-Security-main/http-https
   ```

   On Windows:

   ```powershell
   cd "$HOME\Downloads\Network-Security-main\Network-Security-main\http-https"
   ```

4. Type `ls` to list the files.

**It worked if** you see `compose.yaml` and `Dockerfile`, and a folder called `captures`. In the video, the folder has a shorter path, and there's no `Dockerfile` in it.
That file tells Docker how to make the lab's computers, so you don't need anything else.

## Step 1. Catch the password

1. Start the lab:

   ```
   docker compose up -d
   ```

   The first time, Docker makes the three computers, and that can take a few minutes. **It worked if** you see **Started** three times.

2. Go inside the router:

   ```
   docker compose exec router bash
   ```

   **It worked if** the line starts with `root@router`. Start the recording:

   ```
   tcpdump -i eth0 -w /captures/http.pcap host 10.50.0.10
   ```

   `-i eth0` picks the network connection on the fan's side, `-w` writes it all to a file, and `host` records only what `fan1` sends and gets. **It worked if** it says `listening on eth0`.

3. Open a **second** terminal, go to the same folder, and go inside the fan's computer:

   ```
   docker compose exec fan1 bash
   ```

4. Sign in. `curl` is a small web browser without a window, and `-d` sends form data, exactly like pressing the sign-in button would:

   ```
   curl -d "user=fan1&password=seahorse-test" http://tickets.ghostlobby.test/signin
   ```

   **It worked if** it says:

   ```
   <p>Welcome back, fan1. You are signed in.</p>
   ```

5. Go back to the router's window, wait two seconds, and press `Ctrl + C`. That's the Control key on a Mac too.
6. On your real computer, open Wireshark, choose **File**, **Open**, and pick `http.pcap` in the folder `captures`. Type this in the bar at the top and press **Enter**. A `POST` is a request that sends something to the server:

   ```
   http.request.method == "POST"
   ```

7. Click the one packet that's left, and open the last part, **HTML Form URL Encoded**.

**It worked if** you can read `fan1` and `seahorse-test` in plain letters. Anybody on the path could've read that.

## Step 2. Turn on HTTPS

The server needs a **certificate**, a small signed file that says this key goes with this name. The lab already made one. It's signed by a made-up certificate authority, or **CA**.

1. Open a **third** terminal, go to the same folder, and go inside the web server:

   ```
   docker compose exec web bash
   ```

2. Copy the settings file to the folder where `nginx`, the web server program, looks for it:

   ```
   cp /lab/https.conf /etc/nginx/conf.d/
   ```

3. Look at what's in it:

   ```
   cat /etc/nginx/conf.d/https.conf
   ```

   ```
   server {
       listen 443 ssl;
       server_name tickets.ghostlobby.test;

       ssl_certificate     /lab/web.crt;
       ssl_certificate_key /lab/web.key;
       ssl_protocols       TLSv1.2 TLSv1.3;

       include /etc/nginx/signin.conf;
   }
   ```

   There's port 443, the standard port for HTTPS, then the certificate and its private key, and two versions of **TLS**, Transport Layer Security. TLS does the encrypting.

4. Test the settings:

   ```
   nginx -t
   ```

   **It worked if** it says `test is successful`. Then load them:

   ```
   nginx -s reload
   ```

   It prints one line, `signal process started`.

Now the page has HTTPS. On a real site, you'd also send everybody from `http` over to `https`.

## Step 3. Read the warning

Go back to `fan1`, and visit the page with `https` in front:

```
curl https://tickets.ghostlobby.test/signin
```

It stops with an error, and that's what you want to see:

```
curl: (60) SSL certificate OpenSSL verify result: unable to get local issuer certificate (20)
```

SSL is the old name for TLS. The certificate is fine, but `fan1` has never heard of the CA that signed it. Your browser would show you a full page here that says your connection isn't private.

There's an option to skip that check, and you shouldn't use it. You'd have encryption, but you'd have no idea who's on the other end.

Instead, tell `fan1` to trust this CA. Copy the CA's certificate to the folder for local ones:

```
cp /lab/ca.crt /usr/local/share/ca-certificates/
```

And then update the list:

```
update-ca-certificates
```

**It worked if** it says `1 added, 0 removed; done.` There's also a warning about `rehash`, and you can leave that alone.

**Only do that in the lab.** If you add a stranger's CA on your real computer, they can make a certificate for any website, and your computer is going to believe it.

## Step 4. Send it again

1. In the router's window, start a new recording with a new name:

   ```
   tcpdump -i eth0 -w /captures/https.pcap host 10.50.0.10
   ```

2. On `fan1`, send the same sign-in, with `https` this time:

   ```
   curl -d "user=fan1&password=seahorse-test" https://tickets.ghostlobby.test/signin
   ```

   **It worked if** you get the same answer as before, and no error.

3. Go back to the router's window, wait two seconds, press `Ctrl + C`, and open `https.pcap` in Wireshark.
4. Try the same filter, `http.request.method == "POST"`. The list is empty. Then type this one:

   ```
   tls
   ```

**It worked if** you see `Client Hello`, `Server Hello` and `Application Data`. Your sign-in is in there, and it's just noise.

## Step 5. What can somebody still see?

1. Look at the columns. `10.50.0.10` talked to `10.50.0.230`, and you see when, and how big each packet was. Click one, and you can read port 443 too.
2. Click the first TLS packet, the **Client Hello**. Open **Transport Layer Security**, the record under it, and then **Handshake Protocol: Client Hello**. Scroll down to the extension **server_name**.

**It worked if** you see `tickets.ghostlobby.test` in plain letters. Your computer says which site it wants before the encryption starts.

| | HTTP | HTTPS |
|---|---|---|
| The page, the user and the password | You can read them | Hidden |
| The two addresses, the time and the sizes | You can read them | You can still read them |
| The name of the site | You can read it | You can still read it |

## Clean up

Type `exit` in all three windows, and then, in the lab's folder:

```
docker compose down
```

That removes the lab, and the trusted CA goes with it. Your two recordings stay in `captures`. To remove the lab's image too, use `docker compose down --rmi all`.

## Troubleshooting

| What you see | What to do |
|---|---|
| `curl` says `Could not resolve host`, or the name isn't found | You're not on `fan1`. Only `fan1` knows that name. Look at the start of the line |
| The recording is empty | You sent the form before the recording ran, or you recorded on the wrong connection. Type `ip address` on the router, and pick the one that has `10.50.0.1` |
| The certificate error is still there after the update | The file you copied has to end in `.crt`. The tool skips anything else |
| `https` fails with `Could not connect to server` | `nginx` didn't load the new settings. Do step 2 again on `web`: copy, test, reload |
| `0 packets captured` | The recording started too late, or you stopped it too fast. Start `tcpdump` again, wait for the `listening` line, do the step, and wait two seconds before you press `Ctrl + C` |
| `Cannot connect to the Docker daemon`, or `failed to connect to the docker API` | Docker Desktop isn't running. Open it, give it a minute, and try again |
| `no configuration file provided: not found` | You're in the wrong folder. Go to the folder that has `compose.yaml` in it |
| The container name `/fan1`, `/router` or `/web` `is already in use` | Another lab is still running. Go to that lab's folder and run `docker compose down` |
| `Pool overlaps with other one on this address space` | The same: another lab uses these addresses. Take it down first |
| It says that something in `compose.yaml` isn't allowed | Your Docker Desktop is probably too old for this file. Update it and try again |
| The first start stops at `apt-get update` | Check your internet, turn off a VPN if you use one, and try again |
