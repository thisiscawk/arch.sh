#!/bin/bash
cfdisk -z /dev/sda #nvme0n1 #da disk brogram
mkfs.vfat -F32 /dev/sda1 #nvme0n1p1 / your disk
fatlabel /dev/sda1 BOOT #BOOT label for boot partition 
mkswap -L SWAP /dev/sda2 #nvme0n1p2 / your disk
swapon /dev/sda2 #enable swap on swap partition
mkfs.ext4 -L ROOT /dev/sda3 #nvme0n1p3 / your disk
mount /dev/sda3 /mnt #mount root directory to root partition
mkdir -p /mnt/boot #create directory at /mnt/boot -p creates /mnt/ if /mnt/ does not exist, no error if exists.
mkdir -p /mnt/boot/efi # ^^
mount /dev/sda1 /mnt/boot/efi #mount EFI partition
pacstrap -K /mnt base linux linux-firmware base-devel #install linux 
genfstab -U /mnt >> /mnt/etc/fstab #Generate file system table, so disks automatically mount at boot
#script part
cat > archup2.sh <<EOF 
#!/bin/bash
ln -sf /usr/share/zoneinfo/Europe/Tallinn /etc/localtime
hwclock --systohc
echo "en_US.UTF-8 UTF-8" >> /etc/locale.gen
echo "en_US ISO-8859-1" >> /etc/locale.gen
locale-gen
pacman -S grub os-prober efibootmgr
grub-install --target=x86_64-efi --efi-directory=/boot/efi --bootloader-id=grub
grub-mkconfig -o /boot/grub/grub.cfg
echo "Enter new root password:"
passwd
echo "anonski" > /etc/hostname
echo "127.0.0.1 localhost" >> /etc/hosts
echo "::1       localhost" >> /etc/hosts
echo "KEYMAP=sv-latin1" >> /etc/vconsole.conf
mkinitcpio -P
useradd -m anonski
usermod -aG video,audio,input,power,storage,optical,lp,scanner,dbus,uucp anonski
echo "Enter Password for new user:"
passwd anonski
echo "[multilib]" >> /etc/pacman.conf
echo "Include = /etc/pacman.d/mirrorlist" >> /etc/pacman.conf
pacman -Syyu
pacman -S vim wget curl git btop neofetch openssh dhcpcd 
echo "Port 22" >> /etc/ssh/sshd_config
echo "AddressFamily inet" >> /etc/ssh/sshd_config
echo "PermitRootLogin no" >> /etc/ssh/sshd_config
echo "anonski	ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers
echo "root	ALL=(ALL) ALL" >> /etc/sudoers
sync
exit
EOF
chmod +x archup2.sh
cp ~/archup2.sh /mnt/root/
sync
arch-chroot /mnt sh ~/archup2.sh
umount -R /mnt
reboot
