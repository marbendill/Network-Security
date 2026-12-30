# Network Security Labs

Written instructions and lab files that go with the Marbendill network security videos on
[YouTube](https://www.youtube.com/@MarbendillLLC).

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
| Lab 1: Install Docker Desktop on a Mac | [Docker guide](windows-docker/README.md), steps 1 to 4 |
| Lab 2: Connect Two Computers With Docker | [Docker guide](windows-docker/README.md), steps 5 to 10. Same commands as in the video |
| Lab 3: Install Parallels Desktop on a Mac | Parallels Desktop is a Mac program. Use the [VMware guide](windows-vmware-workstation/README.md), steps 1 to 4 |
| Lab 4: Install Docker on Ubuntu Linux in a VM | You don't need it. Docker Desktop from the Docker guide does the same job |
| Lab 5: Create a Windows 11 VM on a Mac | You don't need it. You already have Windows |
| Lab 6: Shared, Bridged or Host-Only | [VMware guide](windows-vmware-workstation/README.md), steps 9 and 10. The three choices are the same, but VMware calls "shared" **NAT** |
| Lab 7: Install VMware Fusion Pro on a Mac | [VMware guide](windows-vmware-workstation/README.md), steps 1 to 4 |
| Lab 8: Install VirtualBox on a Mac | You don't need it. One program for virtual machines is enough |
| Lab 9: Create a Kali Linux VM on a Mac | [VMware guide](windows-vmware-workstation/README.md), steps 5 to 8. It's easier on Windows, because Kali has a ready-made one |

## Lab files

| Folder | What it is |
|---|---|
| [`two-computers/`](two-computers) | The two small computers of Lab 2, for Windows, Mac and Linux |

Use these labs only on computers you own. Nothing in them is meant to be pointed at real systems.

## License

You're welcome to use these labs to learn, teach and experiment. You just can't make money from them.

- **Code** (Dockerfiles and compose files): [PolyForm Noncommercial 1.0.0](LICENSE).
- **Guides** (the `README.md` files): [CC BY-NC-SA 4.0](LICENSE-docs). Credit "Marbendill" and link to the
  [YouTube channel](https://www.youtube.com/@MarbendillLLC). If you share a changed version, use the same license.

**Instructors** may use these labs in classes, paid or not. Just don't sell the labs themselves or repackage them
into a paid product.

The software you install with these guides (Docker Desktop, VMware Workstation Pro, Kali Linux, Ubuntu and others) keeps its own license.
