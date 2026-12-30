# VMware Workstation Pro on Windows, with Kali Linux

In this guide you install VMware Workstation Pro on a Windows computer. It's free. Then you open a ready-made Kali Linux in it, make
an undo button, and cut it off from the internet so it's safe to practice with.

It replaces **Lab 3**, **Lab 6**, **Lab 7** and **Lab 9** of the videos, which are recorded on a Mac.

**Time:** about two hours the first time, mostly waiting for downloads.

You don't need to know Linux or the command line. Do the steps in order. Every step says what you should see when it
worked. If you see something else, go to [Troubleshooting](#troubleshooting) before you go on.

**We did not try these steps on a Windows computer.** They follow VMware's, Kali's and Microsoft's own guides, read on December 30, 2026
and linked [at the end](#where-these-steps-come-from). For the download page, which you only see after signing in, they follow two
independent articles from 2026. A button may have a slightly different name on your screen.

## Contents

- [What you need](#what-you-need)
- [What goes where](#what-goes-where)
- [Step 1. Check your computer](#step-1-check-your-computer)
- [Step 2. Make the free Broadcom account](#step-2-make-the-free-broadcom-account)
- [Step 3. Download VMware Workstation Pro](#step-3-download-vmware-workstation-pro)
- [Step 4. Install it](#step-4-install-it)
- [Step 5. Download Kali Linux and check it](#step-5-download-kali-linux-and-check-it)
- [Step 6. Unpack it and open it](#step-6-unpack-it-and-open-it)
- [Step 7. Sign in and change the password](#step-7-sign-in-and-change-the-password)
- [Step 8. Take a snapshot, then break it](#step-8-take-a-snapshot-then-break-it)
- [Step 9. Look at the network: NAT](#step-9-look-at-the-network-nat)
- [Step 10. Change it to host-only](#step-10-change-it-to-host-only)
- [Clean up](#clean-up)
- [Troubleshooting](#troubleshooting)
- [Removing everything](#removing-everything)
- [Where these steps come from](#where-these-steps-come-from)

## What you need

- 64-bit Windows 11, version 24H2 or newer. To check, click **Start**, type `winver` and press **Enter**. An older Windows can run
  VMware too, but it may not be able to unpack Kali's file (see [Troubleshooting](#troubleshooting)).
- An Intel or AMD processor from 2017 or later. **It doesn't work on a Windows computer with an ARM processor.** Step 1 shows you how to check.
- 8 GB of memory or more. 16 GB is more comfortable.
- About 40 GB of free disk space. Kali's download is almost 4 GB, and it gets a lot bigger when you unpack and use it.
- An account on your computer that's an administrator.
- An email address, for the free Broadcom account.

## What goes where

```
Your Windows computer: the host
  └─ VMware Workstation Pro: the hypervisor
       └─ Kali Linux: the guest, a virtual machine
```

- A **virtual machine**, or VM, is a whole pretend computer that runs inside your real one.
- Your real computer is the **host**. The system inside the VM is the **guest**.
- The **hypervisor** is the program that runs virtual machines and gives each one a share of the real computer.
- **Kali Linux** is a free operating system that comes with security tools already installed.

You're going to break things in there, and your real computer stays out of it.

## Step 1. Check your computer

1. Click **Start**, type `About your PC`, press **Enter**, and read the line **System type**. You need an **x64-based processor**.
   If it says **ARM-based processor**, stop here. This program isn't made for it.
2. Press `Ctrl + Shift + Esc` to open Task Manager. Click **Performance**, then **CPU**, and look for the word **Virtualization**.

**It worked if** it says **Enabled**. If it says **Disabled**, follow "It says Disabled?" in
[step 1 of the Docker guide](../windows-docker/README.md#step-1-check-that-virtualization-is-on), and come back.

## Step 2. Make the free Broadcom account

VMware belongs to a company called Broadcom, so that's where you get it.

1. Open <https://support.broadcom.com> and click **Register**.
2. Type your email address. They send you a code. Copy it into the page.
3. Fill in your name, your address and a password. Use your real details, because Broadcom checks them before you can download. Make
   the password long, and don't use it anywhere else.
4. If it asks you to build a profile, you can choose to do it later.

**It worked if** you can sign in at <https://support.broadcom.com>.

## Step 3. Download VMware Workstation Pro

This is where a lot of people get lost, because the page was made for big companies. You're not doing anything wrong.

1. Sign in, and look for **My Downloads**. On December 30, 2026, the articles we followed find it in two places: under **My Dashboard**, or under
   **Software**, **VMware Cloud Foundation**.
2. You see a long list of things you can't have. Skip it, and click the link for **Free Software Downloads**.
3. Click **VMware Workstation Pro**, then the one **for Windows**, and then the newest version. The names start with the year, so
   **26H2** is the second half of 2026. Don't take an older one than 26H2: it fixed serious security holes.
4. There's a box that says **I agree to the Terms and Conditions**, and you can't check it yet. Click the link to the terms first. Then check the box.
5. Click the **download** icon. It may ask for your address, for the export rules. Fill it in, submit it, and click download again.
6. The same page shows a **SHA256** value. That's like a fingerprint of the file. Open PowerShell (click **Start**, type `PowerShell`, press **Enter**) and type:

   ```powershell
   Get-FileHash "$HOME\Downloads\VMware-*.exe"
   ```

**It worked if** the long value after `SHA256` is the same as the one on the page, all the way to the end. Capital letters don't matter.
If it's different, delete the file and download it again.

**Don't get it from any other website.** That's how you end up with somebody else's program on your computer.

## Step 4. Install it

1. Open your **Downloads** folder and double-click the file that starts with **VMware**.
2. Windows asks if this app can make changes. Check that the publisher is **VMware** or **Broadcom**, and only then click **Yes**.
3. Click **Next**, accept the license, and leave the folder the way it is.
4. If it says that **Hyper-V** is on, that's okay. Hyper-V is Windows' own hypervisor, and Docker Desktop uses parts of it. VMware can work with it,
   but your VMs can be a little slower. Leave it on if you use Docker.
5. Leave **Check for product updates on startup** checked. You can uncheck the **Customer Experience Improvement Program**, which sends information about how you use it.
6. Click **Next**, **Install**, and **Finish**. If it asks you to restart, save your work and do it.
7. Open **VMware Workstation Pro** from the **Start** menu, and accept the agreement.

**It worked if** you see the window with the **Library** on the left and the **Home** tab in the middle. You don't need a license key anymore, even if older
instructions say so.

## Step 5. Download Kali Linux and check it

1. Open <https://www.kali.org/get-kali/> and go to **Virtual Machines**. Type that address in yourself, because a search can show you an ad for a fake copy.
2. On the **VMware** card, click the download. It's almost 4 GB, so it takes a while.
3. On the same card, click **sum**. You see the file's **SHA256** value.
4. When the download is done, type this in PowerShell:

   ```powershell
   Get-FileHash "$HOME\Downloads\kali-linux-*-vmware-amd64.7z"
   ```

**It worked if** the two values are the same, all the way to the end. If any character is different, delete the file, download it again, and don't open that one.

## Step 6. Unpack it and open it

1. In your **Downloads** folder, right-click the file that ends in `.7z`, choose **Extract All...**, pick a folder with enough space, and click **Extract**.
   This takes several minutes.
2. In VMware, on the **Home** tab, click **Open a Virtual Machine**.
3. Go into the new folder until you find the file that ends in `.vmx`, and open it. Kali shows up in the library on the left.
4. Click **Edit virtual machine settings** and look at **Memory**. If your computer has 16 GB, give Kali 4 GB (4096 MB). With 8 GB, leave it at 2 GB. Click **OK**.
5. Click **Power on this virtual machine**. If it asks if you moved it or copied it, click **I Copied It**.

**It worked if** you see Kali's sign-in screen.

> **Where's my mouse?** If it's stuck inside the VM, press `Ctrl + Alt`.

## Step 7. Sign in and change the password

The user name is `kali`, and the password is `kali` too. Everybody in the world knows that, so change it first.

1. Sign in with `kali` and `kali`.
2. Open a terminal: click the black window icon in the bar at the top.
3. Type this and press **Enter**:

   ```bash
   passwd
   ```

4. Type the old password once and the new one twice. Nothing shows while you type. That's normal.

**It worked if** it says `password updated successfully`. Write the new password down.

## Step 8. Take a snapshot, then break it

A **snapshot** saves the whole VM the way it is right now. That's your undo button.

1. Shut Kali down: in the terminal, type `sudo poweroff`, and then your password.
2. In VMware, choose **VM**, **Snapshot**, **Take Snapshot**. Name it `clean`.
3. Start Kali, sign in, and break something on purpose. This deletes the Documents folder. **Only do this inside the VM:**

   ```bash
   rm -r ~/Documents
   ```

4. Type `ls` to list your files. Documents is gone.
5. Shut Kali down again. In VMware, choose **VM**, **Snapshot**, **Revert to Snapshot**, and say yes.
6. Start Kali, open a terminal, and type `ls`.

**It worked if** Documents is back, like nothing ever happened.

## Step 9. Look at the network: NAT

A VM in VMware can be on three kinds of networks:

| In VMware | In the Mac video | What it means | When you use it |
|---|---|---|---|
| **NAT** | Shared | The VM uses your computer's connection and hides behind it. It can get out, but others on your network can't knock on its door. A new VM usually starts here | Everyday use, updates |
| **Bridged** | Bridged | The VM is its own device on your real network, with its own address. Everybody on that network can reach it | Only when other devices have to reach the VM |
| **Host-only** | Host-Only | The VM can only talk to your Windows computer and to other VMs on the same network | **Labs** |

Let's look at NAT first. In Kali's terminal, type:

```bash
ip -brief address
```

Skip the line that starts with `lo`, that's the computer talking to itself. The other one, usually `eth0`, has the VM's address. Write it down. VMware picks
the numbers when you install it, so yours aren't the same as somebody else's. Then type:

```bash
ip route
```

**It worked if** there's a line that starts with `default`. That's the way out: everything that isn't on the VM's own network goes there.

## Step 10. Change it to host-only

1. In VMware, choose **VM**, **Settings**. On the **Hardware** tab, click **Network Adapter**.
2. Select **Host-only: A private network shared with the host**, and click **OK**.
3. Restart Kali, so it asks for a new address: type `sudo reboot`.
4. Sign in, open a terminal, and type the same two commands:

   ```bash
   ip -brief address
   ip route
   ```

**It worked if** the address is a different one than in step 9, and there's **no line that starts with `default`**. Now this VM has no way to the internet.

**Is it really the host-only network?** In PowerShell on Windows, type `ipconfig` and look for **VMware Network Adapter VMnet1**. The first three numbers of its **IPv4 Address** are the same as
Kali's. The other one, **VMnet8**, is the NAT network.

### Before you use any security tool

- **Stay on host-only for labs.** Check the address every time before you start a tool.
- **Never put Kali on bridged for a lab.** One wrong address, and you're scanning a printer at work.
- **NAT isn't enough either.** On NAT, the VM can still reach the internet and your local network.
- **Only test computers you own**, or have written permission to test.
- Host-only still has your Windows computer on it, so keep Windows updated.
- Files and text can cross between Windows and the VM. To turn that off, choose **VM**, **Settings**, **Options**, **Guest Isolation**, and uncheck **Enable drag and drop** and **Enable copy and paste**.

**Kali needs updates or a new program?** Change it back to NAT, restart it, run `sudo apt update && sudo apt full-upgrade`, and change it back to host-only.

## Clean up

- Take a new snapshot now that Kali is on host-only. A snapshot also saves the settings, so if you go back to `clean`, Kali is on NAT again.
- Delete the VMware installer and the `.7z` file from **Downloads**. **Keep the folder you unpacked.** That's your VM.
- Shut Kali down when you don't need it, and your computer gets that memory back.

## Troubleshooting

| What you see | What to do |
|---|---|
| Broadcom says you're not entitled to the download | You're in the wrong list. Go back to **My Downloads** and use the link for **Free Software Downloads** |
| Broadcom says your account is being checked, or something about trade compliance | Check that your profile has your real name and address. Some accounts get a short review first, so give it some time |
| There's no **Extract All...** for the `.7z` file, or it gives an error | Your Windows is older than version 24H2. Update it in **Settings**, **Windows Update**. If you can't, download Kali's **Installer** image instead, which doesn't need unpacking, and follow [Kali's guide for VMware](https://www.kali.org/docs/virtualization/install-vmware-guest-vm/) |
| The VM doesn't start, with a message about **VT-x** or **AMD-V** | Virtualization is off. Do [step 1](#step-1-check-your-computer) again |
| The VM is slow | Close other programs. If you use Docker Desktop, quit it while you use the VM. With Hyper-V on, some slowness is normal |
| Windows says it's out of memory, or the VM doesn't get enough | Shut the VM down, and give it 2048 MB in **Edit virtual machine settings** |
| `sudo` says `Sorry, try again` | It's the new password from step 7. Check **Caps Lock** |
| After step 10 the old address is still there | Kali hasn't asked for a new one yet. Restart it, and look again |
| There's no address at all | Check in **VM**, **Settings**, **Network Adapter** that **Connected** and **Connect at power on** are checked, and restart Kali |
| You forgot Kali's password | Go back to the snapshot `clean`. If you forgot that one too, delete the VM and do steps 6 and 7 again |

## Removing everything

1. Shut Kali down.
2. In VMware, select it in the library and choose **VM**, **Manage**, **Delete from Disk**. This deletes the VM and everything in it.
3. Don't need VMware anymore? Uninstall it in Windows' **Settings**, **Apps**, like any other app.

## Where these steps come from

Read on December 30, 2026. If a screen looks different from this guide, the maker's page is right.

| What | Page |
|---|---|
| VMware Workstation Pro | [Release notes 26H2](https://techdocs.broadcom.com/us/en/vmware-cis/desktop-hypervisors/workstation-pro/26H2/release-notes/vmware-workstation-pro-26h2-release-notes.html), [processors](https://techdocs.broadcom.com/us/en/vmware-cis/desktop-hypervisors/workstation-pro/26H2/using-vmware-workstation-pro/introduction-and-system-requirements/host-system-requirements-for-workstation-pro/processor-requirements-for-host-systems.html), [installing](https://techdocs.broadcom.com/us/en/vmware-cis/desktop-hypervisors/workstation-pro/26H2/using-vmware-workstation-pro/installing-and-using-workstation-pro/installing-workstation-pro/install-workstation-pro-on-a-windows-host.html), [Hyper-V](https://techdocs.broadcom.com/us/en/vmware-cis/desktop-hypervisors/workstation-pro/26H2/using-vmware-workstation-pro/running-workstation-on-a-hyper-v-enabled-host.html) |
| Snapshots | [Taking one](https://techdocs.broadcom.com/us/en/vmware-cis/desktop-hypervisors/workstation-pro/26H2/using-vmware-workstation-pro/using-virtual-machines-in-workstation-pro-user-guide/taking-snapshots-of-virtual-machines/take-a-snapshot-of-a-virtual-machine.html), [going back](https://techdocs.broadcom.com/us/en/vmware-cis/desktop-hypervisors/workstation-pro/26H2/using-vmware-workstation-pro/using-virtual-machines-in-workstation-pro-user-guide/taking-snapshots-of-virtual-machines/revert-to-a-snapshot.html) |
| Networks | [The three kinds](https://techdocs.broadcom.com/us/en/vmware-cis/desktop-hypervisors/workstation-pro/26H2/using-vmware-workstation-pro/configuring-network-connections/understanding-common-networking-configurations.html), [host-only for a VM](https://techdocs.broadcom.com/us/en/vmware-cis/desktop-hypervisors/workstation-pro/26H2/using-vmware-workstation-pro/configuring-network-connections/configuring-host-only-networking/configure-host-only-networking-for-an-existing-virtual-machine.html), [guest isolation](https://techdocs.broadcom.com/us/en/vmware-cis/desktop-hypervisors/workstation-pro/26H2/using-vmware-workstation-pro/configuring-virtual-machine-option-settings/configuring-guest-isolation-options-for-a-virtual-machine.html) |
| The download page | Two articles, not from the maker: [Pureinfotech](https://pureinfotech.com/download-install-vmware-workstation-pro-free-windows/), [Etechbox](https://etechbox.com/download-vmware-workstation/) |
| Kali Linux | [Get Kali](https://www.kali.org/get-kali/), [the ready-made VMware one](https://www.kali.org/docs/virtualization/import-premade-vmware/), [default password](https://www.kali.org/docs/introduction/default-credentials/) |
| Windows | [Zip and unzip files](https://support.microsoft.com/en-us/windows/experience/storage-filemanagement/zip-and-unzip-files), [Get-FileHash](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.utility/get-filehash), [virtualization](https://support.microsoft.com/en-us/windows/experience/enable-virtualization-on-windows) |

**Before:** [Docker on Windows, and your first network](../windows-docker/README.md)
