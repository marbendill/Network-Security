# Lab 5: A Windows 11 VM on a Mac with Apple silicon

You get Windows 11 in a window on your Mac, with an undo button. These are the clicks, settings and links of the video. Are you on Windows? You don't need
this lab. You already have it.

**What we tried ourselves:** the steps inside Windows, in Windows 11 Pro for ARM (build 26200) with Parallels Desktop 27.1.0 on a Mac with an M3 Max, on
December 29, 2026. We looked at the settings there and didn't change them. The clicks in Parallels' own windows follow
[Parallels' guide](https://docs.parallels.com/landing/pdfm-ug/parallels-desktop-for-mac-27-users-guide/install-or-import-windows/installing-windows)
and [their article about Windows 11](https://kb.parallels.com/en/125375). We didn't record those, so a button may have a slightly different name on your screen.
We also didn't activate Windows.

## What you need

- A Mac with **Apple silicon**. Click the Apple menu, then **About This Mac**. It has to say **Chip**.
- **Parallels Desktop**, installed. Use [Lab 3](../parallels-on-mac/README.md).
- Space on your Mac. Parallels says at least 16 GB for Windows, but [Microsoft asks for 64](https://www.microsoft.com/en-us/windows/windows-11-specifications). Have 64 GB free.
- A **license** for Windows 11 Pro. Read the next part first.

A **virtual machine**, or VM, is a whole pretend computer that runs inside your real one. Your Mac is the **host**, and Windows is the **guest**.

## The license

- You pay for Parallels, and Windows isn't included in that. Every copy of Windows 11 Pro needs its own license, in a VM too.
- A Windows 11 Pro key works for both Intel and ARM. If Windows came with an old PC, its license typically stays with that PC, so read the terms.
- The license terms say that you're only allowed to use Windows if it's licensed and activated. You do that inside Windows, under **Settings**, **System**,
  **Activation**. [Microsoft's page about it](https://support.microsoft.com/en-us/windows/activation/activate-windows)
- Microsoft calls Parallels an authorized solution for Windows 11 Pro and Enterprise on these Macs. On December 28, 2026,
  [their page](https://support.microsoft.com/en-us/windows/experience/platform-variants/options-for-using-windows-11-with-mac-computers-with-apple-m1-m2-and-m3-chips)
  named Parallels up to version 20 and Macs up to the M3, not version 27.

## Step 1. Get Windows 11

1. Click the Parallels icon in the menu bar, and then **Control Center**. That's the list of your virtual machines.
2. Click the **plus** button.
3. Choose **Get Windows 11 from Microsoft**, click **Continue**, and then **Install Windows**. If this is your first VM, Parallels may show you an
   **Install Windows** screen by itself. That's the same thing, so use it.
4. Wait. It downloads and installs by itself, and that can take a while. Parallels picks the version for ARM, the kind of processor in your Mac.
5. When you see **Installation Complete**, click it. Read Microsoft's license agreement, and click **Accept**.

**It worked if** you see the Windows desktop.

## Step 2. Give your account a password

Parallels typically makes you an administrator account with no password. Inside Windows, open **Settings**, **Accounts**, **Sign-in options**, click
**Password**, and add one.

## Step 3. Find the line that says ARM

Inside Windows, open **Settings**, **System**, **About**, and find the part called **Device info**.

**It worked if** the line **System type** says this:

```
64-bit operating system, ARM-based processor
```

The processor line says **Apple Silicon**.

Why do you care? A lot of programs are made for Intel. Windows translates those while they run, and that's called **emulation**. A lot of them work fine. Drivers
don't get translated, and some games and special programs may not run, so try yours first.

## Step 4. Processors, memory and the wall to your Mac

1. Shut Windows down first, because you can't change these while it's running: at the top of your screen, click **Actions**, and then **Shut Down**.
2. In Control Center, right-click the VM and choose **Configure**. Use these settings:

| Where | Setting |
|---|---|
| **Hardware**, **CPU & Memory** | Parallels already picked the numbers, and they recommend those. If Windows is slow and your Mac has at least 16 GB, switch to **Manual**, and try 4 processors and 8 GB. That's also the most you get in the Standard Edition |
| **Hardware**, **Hard Disk** | Do you want a bigger disk? Do it now. Parallels can't resize it once the VM has a snapshot |
| **Security** | Turn on **Isolate Windows from Mac**. By default, Windows can get into your Mac's Desktop, Documents and Downloads, and a snapshot doesn't bring those files back |

## Step 5. Take a snapshot

A **snapshot** saves the VM the way it is right now. That's your undo button.

1. In Control Center, right-click the VM and choose **Manage Snapshots**.
2. Click **New**, name it `clean`, and click **OK**.

**It worked if** `clean` is in the list.

To go back, open the same list, pick `clean`, and click **Go To**. It asks if you want to save the way it is now, and then you're back.

## What doesn't work in here

You can't run a VM inside of this VM. That's called **nested virtualization**, and Windows
[doesn't get it on these Macs](https://kb.parallels.com/en/129497). We turned it on for this VM once, and Windows stopped right after it started. So these are out:

- **Hyper-V**, Microsoft's own program for VMs
- **WSL 2**, the Windows Subsystem for Linux
- **Docker Desktop**, because it needs WSL 2 on ARM. Install [Docker on your Mac](../docker-on-mac/README.md) instead

If you need Linux, make a second VM for it in Parallels, right next to this one.

## Clean up

Shut Windows down when you're done, so your Mac gets its memory back.

The next time you want to try out a new program, do it in there, and then go back to `clean`.

## If yours looks different

| What you see | What to do |
|---|---|
| There's no part called **Device info** | On some versions it's called **Device specifications**. The line you're looking for is still **System type** |
| You can't change the processors | Windows is probably still running or suspended. Shut it down |
| `You need to activate Windows before you can personalize your PC` | That's a Windows without a license. Ours says it too |
