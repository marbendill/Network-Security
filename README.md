# Network Security Labs

Written instructions and lab files that go with the Marbendill network security videos on
[YouTube](https://www.youtube.com/@MarbendillLLC). All the videos, in the order to watch them, are in the
[Network Security Course playlist](https://www.youtube.com/playlist?list=PLIC_T5HCnwew).

The first lab videos are recorded on a Mac. **If you have a Windows computer, use these two guides instead of Labs 1 to 9.**
They're written for beginners: every step says what you should see when it worked.

| Guide | What you do | Time |
|---|---|---|
| [`windows-docker/`](windows-docker/README.md) | Install Docker Desktop on Windows, run your first container, and connect two small computers on a network | About an hour, mostly waiting |
| [`windows-vmware-workstation/`](windows-vmware-workstation/README.md) | Install VMware Workstation Pro on Windows (free), open a Kali Linux virtual machine, make an undo button, and cut it off from the internet | About two hours, mostly waiting |

**Start with the Docker guide.** The VMware guide doesn't work on a Windows computer with an ARM processor. The guide shows you how to check.

## Which guide goes with which video

| Video | On Windows |
|---|---|
| [Lab 1: Install Docker Desktop on a Mac](https://youtu.be/R-UvtWtLhvw) | [Docker guide](windows-docker/README.md), steps 1 to 4 |
| [Lab 2: Connect Two Computers With Docker](https://youtu.be/uJdrE8EbbvQ) | [Docker guide](windows-docker/README.md), steps 5 to 10. Same commands as in the video |
| [Lab 3: Install Parallels Desktop on a Mac](https://youtu.be/Rlr4_QP0uao) | Parallels Desktop is a Mac program. Use the [VMware guide](windows-vmware-workstation/README.md), steps 1 to 4 |
| [Lab 4: Install Docker on Ubuntu Linux in a VM](https://youtu.be/noIbczrSn1Y) | You don't need it. Docker Desktop from the Docker guide does the same job |
| [Lab 5: Create a Windows 11 VM on a Mac](https://youtu.be/zm9BfoKwbsw) | You don't need it. You already have Windows |
| [Lab 6: Shared, Bridged or Host-Only](https://youtu.be/G5h0EQyi1o0) | [VMware guide](windows-vmware-workstation/README.md), steps 9 and 10. The three choices are the same, but VMware calls "shared" **NAT** |
| [Lab 7: Install VMware Fusion Pro on a Mac](https://youtu.be/H74fgTViXrA) | [VMware guide](windows-vmware-workstation/README.md), steps 1 to 4 |
| [Lab 8: Install VirtualBox on a Mac](https://youtu.be/ujyRgXtmH9s) | You don't need it. One program for virtual machines is enough |
| [Lab 9: Create a Kali Linux VM on a Mac](https://youtu.be/ioN51_a7sSg) | [VMware guide](windows-vmware-workstation/README.md), steps 5 to 8. It's easier on Windows, because Kali has a ready-made one |
| [Lab 10: Install Wireshark and Capture Your First Packets](https://youtu.be/omxD4a9cE0A) | Same as in the video. Install Docker with the [Docker guide](windows-docker/README.md) first, then use [`first-packets/`](first-packets/README.md) |
| [Lab 11: Find the Mistake in a Network Diagram](https://youtu.be/2lz66SxbX58) | Same as in the video. Use [`wrong-diagram/`](wrong-diagram/README.md) |
| Lab 12: Watch ARP Happen in Wireshark (video coming) | Same as in the video. Use [`watch-arp/`](watch-arp/README.md) |
| Lab 13: Set IP Addresses by Hand, Then Break Them (video coming) | Same commands as in the video, in the Kali from the [VMware guide](windows-vmware-workstation/README.md). Use [`change-the-mask/`](change-the-mask/README.md) |
| Lab 14: Build a Network With Four Subnets and One Router in Docker (video coming) | Same as in the video. Use [`four-subnets/`](four-subnets/README.md) |
| Lab 15: Split One Switch Into Two VLANs on Kali Linux (video coming) | Same commands as in the video, in the Kali from the [VMware guide](windows-vmware-workstation/README.md). Use [`two-vlans/`](two-vlans/README.md) |
| Lab 16: Add Static Routes by Hand, in Both Directions (video coming) | Same as in the video. Use [`static-routes/`](static-routes/README.md) |
| Lab 17: Turn On OSPF, Then Break a Link (video coming) | Same as in the video. Use [`break-a-link/`](break-a-link/README.md) |
| Lab 18: Capture a TCP Handshake, a Refusal and a Timeout (video coming) | Same as in the video. Use [`three-connections/`](three-connections/README.md) |
| Lab 19: Turn On NAT and Watch Your Address Change (video coming) | Same as in the video. Use [`turn-on-nat/`](turn-on-nat/README.md) |
| Lab 20: DHCP and DNS in Wireshark: Get an Address, Then Look Up a Name (video coming) | Same as in the video, but one command needs quotation marks in PowerShell. They're in the guide. Use [`names/`](names/README.md) |
| Lab 21: Telnet vs SSH in Wireshark: Can You Read the Password? (video coming) | Same as in the video. Use [`telnet-ssh/`](telnet-ssh/README.md) |
| Lab 22: HTTP vs HTTPS: Find a Password in Wireshark, Then Hide It (video coming) | Same as in the video. Use [`http-https/`](http-https/README.md) |
| Lab 23: Build a WireGuard VPN Tunnel and Look Inside It (video coming) | Same as in the video. Use [`vpn-tunnel/`](vpn-tunnel/README.md) |
| Lab 24: Write Your First Suricata Rule and Trigger an Alert (video coming) | Same as in the video. Use [`first-alert/`](first-alert/README.md) |

## All the labs

| Folder | What it is |
|---|---|
| [`docker-on-mac/`](docker-on-mac/README.md) | [Lab 1](https://youtu.be/R-UvtWtLhvw): the commands and links, for a Mac |
| [`two-computers/`](two-computers/README.md) | [Lab 2](https://youtu.be/uJdrE8EbbvQ): two small computers and a ping, for Windows, Mac and Linux |
| [`parallels-on-mac/`](parallels-on-mac/README.md) | [Lab 3](https://youtu.be/Rlr4_QP0uao): the price, the right version and the settings, for a Mac |
| [`docker-on-ubuntu/`](docker-on-ubuntu/README.md) | [Lab 4](https://youtu.be/noIbczrSn1Y): every command, for Ubuntu in a VM on a Mac |
| [`windows-11-on-mac/`](windows-11-on-mac/README.md) | [Lab 5](https://youtu.be/zm9BfoKwbsw): the license, the settings and the snapshot, for a Mac with Apple silicon |
| [`vm-networks/`](vm-networks/README.md) | [Lab 6](https://youtu.be/G5h0EQyi1o0): the three networks and the commands to check them, for Parallels on a Mac |
| [`fusion-on-mac/`](fusion-on-mac/README.md) | [Lab 7](https://youtu.be/H74fgTViXrA): the free download and the settings, for a Mac |
| [`virtualbox-on-mac/`](virtualbox-on-mac/README.md) | [Lab 8](https://youtu.be/ujyRgXtmH9s): the right download, the check and the settings, for a Mac |
| [`kali-on-mac/`](kali-on-mac/README.md) | [Lab 9](https://youtu.be/ioN51_a7sSg): the commands, settings and links, for a Mac with Apple silicon |
| [`first-packets/`](first-packets/README.md) | [Lab 10](https://youtu.be/omxD4a9cE0A): two computers and a packet recorder, for Windows, Mac and Linux |
| [`wrong-diagram/`](wrong-diagram/README.md) | [Lab 11](https://youtu.be/2lz66SxbX58): four computers and a diagram with one mistake, for Windows, Mac and Linux |
| [`watch-arp/`](watch-arp/README.md) | Lab 12 (video coming): four computers and a packet recorder, for Windows, Mac and Linux |
| [`change-the-mask/`](change-the-mask/README.md) | Lab 13 (video coming): two computers with addresses you set by hand, in two Kali VMs or two containers |
| [`four-subnets/`](four-subnets/README.md) | Lab 14 (video coming): five computers in four subnets and one router, for Windows, Mac and Linux |
| [`two-vlans/`](two-vlans/README.md) | Lab 15 (video coming): one switch and four computers made out of software, for a Kali VM |
| [`static-routes/`](static-routes/README.md) | Lab 16 (video coming): two routers that don't know the way yet, for Windows, Mac and Linux |
| [`break-a-link/`](break-a-link/README.md) | Lab 17 (video coming): three routers with OSPF, for Windows, Mac and Linux |
| [`three-connections/`](three-connections/README.md) | Lab 18 (video coming): three computers and three connections to record, for Windows, Mac and Linux |
| [`turn-on-nat/`](turn-on-nat/README.md) | Lab 19 (video coming): a router without NAT and a pretend internet, for Windows, Mac and Linux |
| [`names/`](names/README.md) | Lab 20 (video coming): a computer without an address and a server that hands them out, for Windows, Mac and Linux |
| [`telnet-ssh/`](telnet-ssh/README.md) | Lab 21 (video coming): two ways to sign in to the same computer, for Windows, Mac and Linux |
| [`http-https/`](http-https/README.md) | Lab 22 (video coming): a sign-in page and its certificate, for Windows, Mac and Linux |
| [`vpn-tunnel/`](vpn-tunnel/README.md) | Lab 23 (video coming): two locations and a tunnel between them, for Windows, Mac and Linux |
| [`first-alert/`](first-alert/README.md) | Lab 24 (video coming): a web server and a box that watches the traffic, for Windows, Mac and Linux |

Labs 1 and 3 to 9 are written steps, without files. To get everything at once, click the green **Code** button at the top of the page, and then **Download ZIP**.

Use these labs only on computers you own. Nothing in them is meant to be pointed at real systems.

## Handouts

| File | What it is |
|---|---|
| [`protocols-on-one-page.pdf`](handouts/protocols-on-one-page.pdf) | Lecture 41 (video coming): eight protocols for mail, files and network health, with their ports and the safer versions, on one page to print |

## License

You're welcome to use these labs to learn, teach and experiment. You just can't make money from them.

- **Code** (Dockerfiles and compose files): [PolyForm Noncommercial 1.0.0](LICENSE).
- **Guides** (the `README.md` files, the diagram and the handouts): [CC BY-NC-SA 4.0](LICENSE-docs). Credit "Marbendill" and link to the
  [YouTube channel](https://www.youtube.com/@MarbendillLLC). If you share a changed version, use the same license.

**Instructors** may use these labs in classes, paid or not. Just don't sell the labs themselves or repackage them
into a paid product.

The software you install with these guides (Docker Desktop, VMware Workstation Pro, Kali Linux, Ubuntu and others) keeps its own license.
