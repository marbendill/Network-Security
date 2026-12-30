# Lab 8: VirtualBox on a Mac

You install VirtualBox. It's free, and it runs a second computer in a window. These are the steps, the command and the links of the video.
Are you on Windows? One program for virtual machines is enough: use [our VMware guide](../windows-vmware-workstation/README.md).

**What we tried ourselves:** we looked at the download page and the manual on December 29, 2026, and VirtualBox 7.2.18 is installed on our Mac with macOS 27.3.1. We did **not** write
down the installation click by click, and we didn't start a virtual machine in it. The steps follow
[Oracle's manual](https://docs.oracle.com/en/virtualization/virtualbox/7.2/user/installation.html) and Apple's pages, so a button may have a slightly different name on your screen.

## What goes where

```
Your Mac: the host
  └─ VirtualBox: the hypervisor
       └─ the guest, a virtual machine (comes later)
```

- A **virtual machine**, or VM, is a whole pretend computer that runs inside your real one.
- The **hypervisor** is the program that runs virtual machines.

## Step 1. Which Mac do you have?

Click the Apple menu, top left, and then **About This Mac**.

| It says | You have | Your download |
|---|---|---|
| **Chip**, and then Apple M1 or something like it | Apple silicon | **macOS / Apple Silicon hosts** |
| **Processor**, and then Intel | an Intel Mac | **macOS / Intel hosts** |

Look at your macOS version too. On December 29, 2026, [the manual's list](https://docs.oracle.com/en/virtualization/virtualbox/7.2/user/installation.html) went from macOS 13 to 26.

**You're on macOS 27?** People do run it there, but it's not on the list yet, and some of them have [network trouble](https://github.com/VirtualBox/virtualbox/issues/941).
[VMware Fusion Pro](../fusion-on-mac/README.md) is free too, and it does list macOS 27.

## Step 2. Download it

1. Open <https://www.virtualbox.org> and click **Download**. Type the address in yourself, because a search can show you an ad for a fake copy.
2. Click the link that matches your Mac.

## Step 3. Check the file

You check the file's fingerprint, its **checksum**. If one byte changes, the fingerprint changes.

1. On the download page, under **File Checksums**, open the **SHA256 checksums**, and find the line with the name of your file.
2. Open Terminal (Command and space bar, type `Terminal`, press Return). Type `shasum -a 256` and a space, but don't press Return yet.
3. Drag the file from your **Downloads** folder into the window, so you don't have to type its name. It looks something like this:

   ```bash
   shasum -a 256 ~/Downloads/VirtualBox-*.dmg
   ```

4. Press Return.

**It worked if** the long line matches the one on the page, all the way to the end. If it doesn't, delete the file and download it again.

## Step 4. Install it

1. In your **Downloads** folder, double-click the file that ends in `.dmg`. It's a disk image, and it opens up like a little disk.
2. Double-click **VirtualBox.pkg**. That starts the installer.
3. Click **Continue**, read the license, agree to it, and click **Install**.
4. Type your Mac's password. That's normal, because you're adding something for the whole computer.

**It worked if** it says that the installation was successful. Close it.

**Your Mac blocks it?** Open **System Settings**, **Privacy & Security**, and scroll down. If there's a button that says **Open Anyway**, you have about an hour to use it. Look at the name first:
Apple says that clicking past this warning is [the most common way that Macs get infected](https://support.apple.com/guide/mac-help/open-a-mac-app-from-an-unknown-developer-mh40616/mac).
Only do it if you got the file from virtualbox.org yourself.

## Step 5. Look around

1. Open **VirtualBox** from your **Applications** folder. This window is the VirtualBox Manager.
2. **Machines**, on the side, is where your virtual machines are going to show up.
3. **New** is the button that makes one.
4. There's a choice between **Basic** and **Expert**. Stay on Basic for now, because it shows you less stuff.

**It worked if** VirtualBox is open and the list is empty.

## Clean up

Eject the little disk, and put the `.dmg` file in the trash. If you want VirtualBox gone someday, open the same disk image. There's an uninstall icon in it.

## If yours looks different

| What you see | What to do |
|---|---|
| It says that it won't run on your Mac | You probably got the other download. Check **About This Mac** again, throw that file away, and get the other one |
| Older instructions want you to approve a kernel extension | Skip it. VirtualBox [stopped using those on the Mac](https://www.virtualbox.org/wiki/Changelog-7.0) in version 7 |
| A VM won't start later on | On Apple silicon, the guest has to be made for ARM. Look for `arm64` in the name of what you download |
