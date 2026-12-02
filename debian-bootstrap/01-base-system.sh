#!/bin/bash
## must be run as sudo or root

export RELEASE=trixie
export LABEL=debianbtsp
export MNT=/mnt
export DEVICE=/dev/sde1

/usr/sbin/mkfs.ext4 -L $LABEL $DEVICE
UUID=$(blkid -o value -s UUID $DEVICE)

/usr/sbin/mount $DEVICE $MNT

/usr/sbin/debootstrap --arch=amd64 $RELEASE $MNT http://deb.debian.org/debian

/usr/bin/mount --bind /dev     $MNT/dev
/usr/bin/mount --bind /dev/pts $MNT/dev/pts
/usr/bin/mount -t proc proc    $MNT/proc
/usr/bin/mount -t sysfs sys    $MNT/sys
/usr/bin/mount -t tmpfs tmpfs  $MNT/run

/usr/bin/cp /etc/resolv.conf $MNT/etc/resolv.conf
/usr/bin/echo $LABEL > $MNT/etc/hostname
/usr/bin/echo "127.0.0.1 localhost $LABEL" > $MNT/etc/hosts

/usr/sbin/chroot $MNT apt update
/usr/sbin/chroot $MNT apt install -y linux-image-amd64 initramfs-tools sudo locales network-manager iw \
    pciutils usbutils automake autoconf gcc make cmake git meson curl vim efibootmgr rfkill \
    firmware-linux firmware-iwlwifi firmware-realtek keyboard-configuration console-setup

/usr/sbin/chroot $MNT systemctl enable console-setup.service keyboard-setup.service NetworkManager.service

/usr/bin/echo "root:root" | /usr/sbin/chroot $MNT chpasswd
/usr/bin/echo "UUID=$UUID /  ext4  errors=remount-ro  0  1" > $MNT/etc/fstab

/usr/bin/sed -i 's/^# *fr_FR.UTF-8 UTF-8/fr_FR.UTF-8 UTF-8/' $MNT/etc/locale.gen
/usr/sbin/chroot $MNT locale-gen
/usr/sbin/chroot $MNT update-locale LANG=fr_FR.UTF-8
/usr/bin/sed -i 's/^XKBLAYOUT=.*/XKBLAYOUT="fr"/' $MNT/etc/default/keyboard

for p in {proc,sys,dev/pts,dev,run} ; do /usr/bin/umount $MNT/$p; done

/usr/bin/umount $MNT
echo "done."

### manual steps after completion :
## connect to wifi 
# $ nmcli device wifi connect "SSID" password "XXXX"
#
## add a user with sudo access :
# useradd -m -s /bin/bash -G sudo bob
# passwd bob
# echo "bob ALL=(ALL:ALL) ALL" > /etc/sudoers.d/bob
# chmod 440 /etc/sudoers.d/bob
# visudo -c
