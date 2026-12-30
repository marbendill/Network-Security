# Lab 7: VMware Fusion Pro on a Mac

You install VMware Fusion Pro. It's free, and it runs a whole second computer in a window. These are the steps and links of the video. Are you on Windows? There, the
program is called VMware Workstation Pro, and the menus are different. Use [our VMware guide](../windows-vmware-workstation/README.md).

**What we tried ourselves:** we opened Broadcom's front page, its sign-in page and the release notes on December 29, 2026. We did **not** install Fusion for this guide.
The steps follow Broadcom's own pages for version 26H2. For the download page, which you only see after signing in, they follow two independent articles from 2026
([one](https://pureinfotech.com/download-install-vmware-workstation-pro-free-windows/), [two](https://etechbox.com/download-vmware-workstation/)). Those are about Workstation,
and the second one says that it's almost the same for Fusion. A button may have a slightly different name on your screen.

## What goes where

```
Your Mac: the host
  └─ VMware Fusion Pro: the hypervisor
       └─ the guest, a virtual machine (comes later)
```

- A **virtual machine**, or VM, is a whole pretend computer that runs inside your real one.
- The **hypervisor** is the program that runs virtual machines.

## Step 1. Check your Mac

Click the Apple menu, top left, and then **About This Mac**.

| Look at | What you need |
|---|---|
| macOS | Version 15 or later. On macOS 27, you need Fusion **26H2 or newer**. The older ones [can crash there](https://techdocs.broadcom.com/us/en/vmware-cis/desktop-hypervisors/fusion-pro/26H2/release-notes/vmware-fusion-26h2-release-notes.html) |
| Memory | At least 8 GB. 16 GB is a lot more comfortable |
| **Chip** or **Processor** | Chip means Apple silicon, Processor means Intel. Version 26H2 works on both. Broadcom says that the next big version is only going to be for Apple silicon |

## Step 2. Get the free download

VMware belongs to a company called Broadcom, so that's where you get it.

1. Open <https://support.broadcom.com> and click **Register**.
2. Type your email address. They send you a code. Copy it into the page, and choose a password.
3. Sign in, and look for **My Downloads**. On December 28, 2026, the articles we followed find it in two places: under **Software**, **VMware Cloud Foundation**, or under **My Dashboard**.
4. Skip the long list, and click the link for the **free software downloads**.
5. Click **VMware Fusion**, and choose the newest version. It has the latest security fixes. It's one file for both kinds of Mac.
6. The box **I agree** doesn't work? Open the terms and conditions first, and then check it.
7. Click **Download**. It might ask for your address, for the export rules. Fill in your real details.

**It worked if** you have a file that ends in `.dmg` in your **Downloads** folder.

**Don't get it from any other website.** You don't know what's in that file.

## Step 3. Install it

1. Open your **Downloads** folder and double-click the file. It's a disk image, and it opens up like a little disk.
2. A window opens with an icon that says to double-click it. Do that.
3. Type your Mac's password. That's normal, because it adds something for the whole computer.
4. You might get another question or two from macOS. Read each one, and look for the name **VMware** on it. If it's there, allow it. If it sends you to **System Settings**, look
   under **General**, and then **Login Items & Extensions**. On an older macOS, it's under **Privacy & Security**.

## Step 4. Open it and look around

1. Open **VMware Fusion** from your **Applications** folder. If there's an agreement, read it and accept it.
2. You don't need a license key anymore. Older instructions tell you to pick a free option or to type in a key. You can skip that.
3. The **Virtual Machine Library** opens. That's where your virtual machines are going to show up.
4. To make one, you go to **File**, and then **New**. You can drag the file for a system right into that window. You don't have one yet, so close it again.

**It worked if** Fusion is open and the library is empty.

## Clean up

Eject the little disk, and put the `.dmg` file in the trash.

## If yours looks different

| What you see | What to do |
|---|---|
| You make a VM later, and it won't start | Check the processor first. On Apple silicon, the guest has to be made for ARM. Look for `arm64` in the name of what you download. `amd64` or `x86` is made for Intel, and it's not going to run |
| You have two hypervisors on your Mac, and a VM acts up | Only run one of them at a time. They both want the same part of the processor |
| An alert about a system extension | [Apple's page about it](https://support.apple.com/en-us/120363) |

VMware's own pages: [install Fusion Pro](https://techdocs.broadcom.com/us/en/vmware-cis/desktop-hypervisors/fusion-pro/26H2/using-vmware-fusion/getting-started-with-vmware-fusion/install-fusion.html),
[what it needs](https://techdocs.broadcom.com/us/en/vmware-cis/desktop-hypervisors/fusion-pro/26H2/using-vmware-fusion/getting-started-with-vmware-fusion/system-requirements-for-vmware-fusion.html),
[why it's free](https://blogs.vmware.com/cloud-foundation/2024/11/11/vmware-fusion-and-workstation-are-now-free-for-all-users/).

Do you want to put Kali Linux in it? That's [Lab 9](../kali-on-mac/README.md).
