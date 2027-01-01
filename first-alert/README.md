# Lab 24: Write your first Suricata rule and trigger an alert

You write your own alarm. When somebody asks a web server for its admin page, you get a warning, and you read it piece by piece. These are the files and commands of the video, and they're the same on Windows and on a Mac.

**What we tried ourselves:** every command in the steps below, and the rule, with Docker Desktop on a Mac, on December 31, 2026. The version for Intel and AMD processors builds and its
programs start. We did **not** try it on a Windows computer. The lab uses a kind of network called macvlan.
[Docker's page](https://docs.docker.com/engine/network/drivers/macvlan/) says that it isn't supported in Docker Desktop. It worked in ours.

## What you need

- **Docker Desktop**, installed and running. On Windows, use [our Docker guide](../windows-docker/README.md). On a Mac, use [Lab 1](../docker-on-mac/README.md).
- Internet for the first start. After that, the lab runs without it.

**Only watch traffic on a network that you own, or where you have permission in writing, and only send requests like these to your own server.** This lab is yours, so here you're fine.

**Suricata** is a free program that watches network traffic, and warns you when something matches a rule. That's called **intrusion detection**. There are three computers at Ghost Lobby, a made-up music venue:

```
outsider ------ fw ------ web
```

| Computer | IP address | What it is |
|---|---|---|
| `outsider` | `203.0.113.66` | A stranger on a pretend internet |
| `fw` | `203.0.113.10` and `10.50.0.225` | The box in the middle. All the traffic goes through it, and Suricata runs here |
| `web` | `10.50.0.230` | The web server |

## Get the files

1. Open <https://github.com/marbendill/Network-Security>, click the green **Code** button, and then **Download ZIP**.
2. Unzip it. On a Mac, double-click the file. On Windows, right-click it, choose **Extract All...**, and click **Extract**.
3. Open a terminal and go to the lab's folder. That's Terminal on a Mac, and PowerShell on Windows. `cd` means change directory.

   On a Mac:

   ```bash
   cd ~/Downloads/Network-Security-main/first-alert
   ```

   On Windows:

   ```powershell
   cd "$HOME\Downloads\Network-Security-main\Network-Security-main\first-alert"
   ```

4. Type `ls` to list the files.

**It worked if** you see `compose.yaml` and `Dockerfile`. In the video, the folder has a shorter path, and there's no `Dockerfile` in it.
That file tells Docker how to make the lab's computers, so you don't need anything else.

## Step 1. Start Suricata

1. Start the lab:

   ```
   docker compose up -d
   ```

   The first time, Docker makes the three computers, and that can take a few minutes. **It worked if** you see **Started** three times.

2. Go inside the box in the middle:

   ```
   docker compose exec fw bash
   ```

   **It worked if** the line starts with `root@fw`.

3. Start Suricata:

   ```
   suricata -c /lab/suricata.yaml -i outside -D
   ```

   `-c` is the settings file. `-i` is the network card it listens on, and ours is called `outside`, because it faces the internet. `-D` keeps it running in the background.

**It worked if** it prints one line and gives you the prompt back:

```
i: suricata: This is Suricata version 8.0.3 RELEASE running in SYSTEM mode
```

Your version can be a newer one.

## Step 2. Read a rule

There's one rule in the file already:

```
cat /lab/rules/ghost.rules
```

```
alert icmp any any -> 10.50.0.230 any (msg:"LAB ping to web"; itype:8; sid:1000001; rev:1;)
```

Read it from left to right:

| Part | What it means |
|---|---|
| `alert` | The action: warn me |
| `icmp` | The protocol. ICMP is the Internet Control Message Protocol, and that's what ping uses |
| `any any` | From any address and any port. A ping doesn't use ports, so the second one only fills the spot |
| `-> 10.50.0.230 any` | To our web server |
| `msg` | The text you're going to see in the alert |
| `itype:8` | A ping request, so not the answer |
| `sid` | The rule's own number. Your own rules start at one million |
| `rev` | The version. It goes up when you change the rule |

So it says: warn me when anybody pings our web server. A ping is a way to find out if a machine is there.

## Step 3. Write your own

1. Open the file in `nano`, a small text editor:

   ```
   nano /lab/rules/ghost.rules
   ```

   It may say that the file is meant to be read-only. You can save it anyway.

2. Go down to the empty line under the first rule with the arrow key, and type or paste this. It has to be **one line**. `nano` folds it on the screen, and that's fine:

   ```
   alert http any any -> 10.50.0.230 any (msg:"LAB admin page requested"; flow:established,to_server; http.uri; content:"/admin"; nocase; sid:1000002; rev:1;)
   ```

3. Press `Ctrl + O` and **Enter** to save, and `Ctrl + X` to leave. That's the Control key on a Mac too.

| Part | What it means |
|---|---|
| `http` | The Hypertext Transfer Protocol, so web traffic |
| `flow:established,to_server` | Only an open connection, and only what the visitor sends |
| `http.uri` | The page they're asking for |
| `content:"/admin"` | What to look for in there |
| `nocase` | Capital letters don't make a difference |
| `sid:1000002` | A new number, because two rules can't share one |

Each option ends with a semicolon, and that's the part people forget.

## Step 4. Test it and load it

1. Test it first. `-T` checks the settings and the rules, and then it stops:

   ```
   suricata -T -c /lab/suricata.yaml
   ```

   **It worked if** the last line says:

   ```
   i: suricata: Configuration provided was successfully loaded. Exiting.
   ```

2. Suricata is still running with the old rules, so send it a signal. The command is called `kill`, but with `USR2` it doesn't stop anything. It tells Suricata to read its rules again:

   ```
   kill -USR2 $(pidof suricata)
   ```

   It says nothing. Give it five seconds before you go on.

## Step 5. Set it off

1. Open a **second** terminal, go to the same folder, and go inside the stranger's computer:

   ```
   docker compose exec outsider bash
   ```

2. Ask for the normal page. `curl` is a program that fetches web pages:

   ```
   curl http://10.50.0.230/
   ```

   **It worked if** you see `Ghost Lobby tickets`. This one shouldn't set anything off.

3. Then ask for the admin page:

   ```
   curl http://10.50.0.230/admin
   ```

   It says `404 Not Found`, because there's no such page. That doesn't matter. Our rule is about somebody asking.

## Step 6. Read the alert

Go back to `fw`, and print the log:

```
cat /lab/logs/fast.log
```

**It worked if** there's one line, for `/admin`, and nothing for the normal page:

```
01/01/2027-03:00:07.228535  [**] [1:1000002:1] LAB admin page requested [**] [Classification: (null)] [Priority: 3] {TCP} 203.0.113.66:38644 -> 10.50.0.230:80
```

| Part | What it tells you |
|---|---|
| `01/01/2027-03:00:07` | When. It's in UTC, because the lab's clock is, so it can be some hours off from yours. In ours, it was still the evening of December 31 |
| `1:1000002:1` | Which rule. Yours is the number in the middle |
| `LAB admin page requested` | The message you wrote |
| `203.0.113.66:38644 -> 10.50.0.230:80` | Who did it, and to which server and port |

Did they get in? This line doesn't tell you that. It's just an alarm, and the next thing you'd do is look at the web server's own log.

And it can be wrong too. If you had a page called `/administration`, this rule would go off for that one as well, because `/admin` is in there. So you'd make the rule tighter.

## Clean up

Type `exit` in both windows. If you want to keep your rules, copy that file to the lab's folder first:

```
docker compose cp fw:/lab/rules/ghost.rules my-ghost.rules
```

And then:

```
docker compose down
```

To remove the lab's image too, use `docker compose down --rmi all`.

## Troubleshooting

| What you see | What to do |
|---|---|
| There's no alert | Run the test with `-T` again. Most of the time it's a missing semicolon, or the rule got split over two lines. The error shows you the rule, the file and the line |
| The test is fine, and there's still no alert | Did you send the `kill -USR2` signal after you saved the file? Send it again, wait five seconds, and ask for `/admin` one more time |
| The signal is sent, and there's still no alert | Make sure you typed `http` in the address. Suricata can't read the page name in encrypted web traffic |
| `cat` says that there's no `fast.log` | Suricata isn't running. Do step 1 again, from the `suricata` line |
| `Cannot connect to the Docker daemon`, or `failed to connect to the docker API` | Docker Desktop isn't running. Open it, give it a minute, and try again |
| `no configuration file provided: not found` | You're in the wrong folder. Go to the folder that has `compose.yaml` in it |
| The container name `/outsider`, `/fw` or `/web` `is already in use` | Another lab is still running. Go to that lab's folder and run `docker compose down` |
| `Pool overlaps with other one on this address space` | The same: another lab uses these addresses. Take it down first |
| It says that something in `compose.yaml` isn't allowed | Your Docker Desktop is probably too old for this file. Update it and try again |
| The first start stops at `apt-get update` | Check your internet, turn off a VPN if you use one, and try again |
