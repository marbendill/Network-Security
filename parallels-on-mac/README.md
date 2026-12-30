# Lab 3: Parallels Desktop on a Mac, set up for Linux

You install Parallels Desktop, a program that runs a second computer in a window. The Linux itself comes in a later lab. These are the settings and
links of the video. Are you on Windows? Parallels Desktop is a Mac program, so use [our VMware guide](../windows-vmware-workstation/README.md).

**What we tried ourselves:** we read the prices and the trial page on December 29, 2026, and we use Parallels Desktop 27.1.0 on a Mac with Apple silicon.
We did **not** write down the installation click by click. Those steps follow
[Parallels' own guide](https://docs.parallels.com/landing/pdfm-ug/parallels-desktop-for-mac-27-users-guide/install-or-upgrade-parallels-desktop/installing-parallels-desktop),
so a button may have a slightly different name on your screen. We didn't try version 26 on an Intel Mac.

## What goes where

```
Your Mac: the host
  └─ Parallels Desktop: the hypervisor
       └─ Linux: the guest, a virtual machine (comes later)
```

- A **virtual machine**, or VM, is a whole pretend computer that runs inside your real one.
- The **hypervisor** is the program that runs virtual machines.

## Step 1. Check the price first

This one costs money, and the price changes a lot. Look at [today's price](https://www.parallels.com/products/desktop/buy/). On December 29, 2026, it was:

| Edition | Normal price for a year | In the sale of that day |
|---|---|---|
| Standard | $99.99 | $54.99 |
| Pro | $119.99 | $65.99 |

- **Trial:** [free for 14 days](https://www.parallels.com/products/desktop/trial/) from when you turn it on. You don't have to buy anything to start it.
- **Student or teacher:** [50% off the Pro Edition](https://www.parallels.com/plans/education/), and you have to verify that you're in school.
- **Free programs that do the same job:** [VMware Fusion Pro](../fusion-on-mac/README.md) and [VirtualBox](../virtualbox-on-mac/README.md).

## Step 2. Pick your version

Click the Apple menu, top left, and then **About This Mac**.

| It says | You have | You want |
|---|---|---|
| **Chip** | Apple silicon | Version **27**. It needs macOS 14.7 or newer |
| **Processor** | an Intel Mac | Version **26**. Version 27 doesn't run on an Intel Mac at all |

Parallels supports version 26 [until August 26, 2027](https://kb.parallels.com/en/131175). What each version needs is on
[their list](https://kb.parallels.com/en/124223).

## Step 3. Install it

1. Download the trial from [Parallels' website](https://www.parallels.com/products/desktop/trial/). It asks for an email address first.
2. Open your **Downloads** folder and double-click the file that ends in `.dmg`. That's a disk image, and it opens up like a little disk.
3. Double-click the **Install** icon and follow the steps.
4. Your Mac asks if you're sure, because it came from the internet. Look for the name **Parallels**, and then click **Open**.
5. Read the license and accept it.
6. Type your Mac's password. That's normal, because this gets installed for the whole computer.
7. It might ask about your folders, or about something that runs in the background. If it has the name Parallels on it, you can allow it. If it sends you to
   **System Settings**, look in **General**, and then **Login Items & Extensions**.

**It worked if** Parallels Desktop opens.

## Step 4. Say no to Windows

1. As soon as it opens, Parallels offers to install Windows 11. **Don't click Install Windows.** That starts a really big download. Close that window.
2. When it asks you to sign in and you don't have an account, choose that you're a new user and make one.
3. Click **Try Free for 14 days**.
4. Put the end date in your calendar right now. That way, you decide if you want to pay.

You didn't break anything. You can add Windows later: [Lab 5](../windows-11-on-mac/README.md).

## Step 5. Find the plus button

1. Click the Parallels icon in the menu bar, at the top of your screen, and then **Control Center**. That's the list of your virtual machines.
2. Click the **plus** button. The **Installation Assistant** opens.
3. Look for the choice that installs from an **image file**. That's where a Linux file goes. There are also some ready-made Linux machines that you can
   download right there.
4. Close it again.

**It worked if** Parallels is open, the Control Center is empty, and you know where the plus button is.

## Clean up

- Eject the little disk, and put the `.dmg` file in the trash.
- You don't want to keep Parallels? Let the trial run out.

## If yours looks different

| What you see | What to do |
|---|---|
| It can't be installed on this Mac | You probably have an Intel Mac and version 27. Get version 26. Parallels' page about it: [KB 131175](https://kb.parallels.com/en/131175) |
| A Linux won't start later on | On Apple silicon, the file has to be made for ARM. Look for `arm64` in its name. [Parallels' page about Ubuntu](https://kb.parallels.com/en/128445) |
| An alert about a system extension | [Apple's page about it](https://support.apple.com/en-us/120363) |
