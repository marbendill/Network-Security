# Lab 9: A Kali Linux VM on a Mac with Apple silicon

The commands, settings and links of the video. Are you on Windows? Use [our VMware guide](../windows-vmware-workstation/README.md), steps 5 to 8.

## Download the installer and check it

1. Open <https://www.kali.org/get-kali/>, choose **Installer Images**, and switch the page to **Apple Silicon**. You want the one called **Installer**.
2. The file name has to say `arm64`. If it says `amd64`, it's the one for Intel, and it won't start on your Mac.
3. Open Terminal and make the file's fingerprint. When we wrote this, the newest version was 2026.4. **Use the name of the file you have:**

   ```bash
   cd ~/Downloads
   shasum -a 256 kali-linux-2026.4-installer-arm64.iso
   ```

4. On Kali's page, click **sum** next to the download and compare the two.

**It worked if** every character is the same. If not, delete the file and download it again.

## Settings for the VM

| Setting | Value |
|---|---|
| Processors | 2 |
| Memory | 4 GB |
| Disk | 30 GB. Get it right the first time: [Parallels can't resize it](https://docs.parallels.com/landing/pdfm-ug/parallels-desktop-for-mac-27-users-guide/advanced-topics/working-with-virtual-machines/saving-snapshots-of-a-virtual-machine) while the VM has a snapshot |
| System, in VMware Fusion | Debian, 64-bit Arm |
| System, in Parallels | Ubuntu, if it doesn't recognize Kali |

Kali's own pages, with pictures: [VMware Fusion](https://www.kali.org/docs/virtualization/install-vmware-silicon-host/) and
[Parallels](https://www.kali.org/docs/virtualization/install-parallels-guest-vm/).

There's no ready-made user on this one. The only way in is the user and the password you make during the installation, so write them down.

## Try the snapshot

Shut Kali down, take a snapshot, and name it `clean`. Then start Kali and open a terminal.

**Only do this inside the Kali VM. On your Mac, the same command deletes your own documents, and there's no undo.**

```bash
rm -r ~/Documents
ls
```

`Documents` is gone. Shut Kali down, go back to the snapshot `clean`, and start it again.

**It worked if** `ls` shows `Documents` again.

## If yours looks different

| What you see | What to do |
|---|---|
| The VM doesn't start from the ISO | Look at the file name. It has to say `arm64` |
| You're back in the installer after the restart | Shut it down, disconnect the disc in the VM's settings, and start it again |

Use Kali's tools only on computers and networks that you own, or where you have permission in writing.
