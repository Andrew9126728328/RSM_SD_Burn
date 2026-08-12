#!/bin/sh 

exit_on_error()
{
	if [ $? = 0 ]; then
		return
	fi
	text=$1
	echo "$text, exit"
	exit 1
}

dev=${1:-"/dev/mmcblk0"}
if [ "$dev" = "" ];then
	echo "uasge: burn_mmc.sh /dev/mmcblk0"
	exit 1
fi
#fw=/mnt/store/burn_to_emmc
script_path=$(readlink -f "$0")
fw=$(dirname "${script_path}")
mp=/tmp/mp
mkdir -p $mp

#umount
for i in 3 2 1; do
	if [ ! -e ${dev}p${i} ]; then
		#no partition
		continue
	fi
	if ! grep -q ${dev}p${i} /proc/mounts; then
		#not mounted
		continue
	fi
	umount ${dev}p${i}
	exit_on_error "cant umount ${dev}p${i}"
done

#erase u-boot envs
sudo dd if=/dev/zero of=${dev} seek=3 bs=1M count=1
#burn
sleep 1
echo 'o n p 1 32768 +1G n p 3 4227072 +4G a 1 w' | tr ' ' '\n' | fdisk -u ${dev}
#echo 'o n p 1 32768 +1G n p 2 2129920 +1G n p 3 4227072 +4G a 1 w' | tr ' ' '\n' | fdisk -u ${dev}
exit_on_error "cant write partitions table to ${dev}"
dd if=${fw}/idblock.bin of=${dev} seek=64
exit_on_error "cant write ${fw}/idblock.bin to ${dev}"
dd if=${fw}/uboot.itb of=${dev} seek=16384
exit_on_error "cant write ${fw}/uboot.itb to ${dev}"
mkfs.ext4 -F ${dev}p1
mkdir -p /opt
mount ${dev}p1 /opt/
#cd /mnt/store/
cd ${fw}
cp -ra Image extlinux rk-kernel.dtb dbk-10.dtb rootfs.cpio.gz /opt/
#cp -ra Image extlinux rk-kernel.dtb rk3568-inmys-smarc-evm.dtb rootfs.cpio.gz /opt/
mv /opt/extlinux/extlinux.conf  /opt/extlinux/extlinux.conf.sd
mv /opt/extlinux/extlinux.conf.emmc  /opt/extlinux/extlinux.conf
umount /opt
mkfs.ext4 -F -L STORE ${dev}p3
exit_on_error "cant do mkfs.ext4 on ${dev}p3"
dd if=rootfs.ext4 of=${dev}p3 bs=1M
exit_on_error "cant write rootfs(${fw}/rootfs.ext) to ${dev}p3"
e2fsck -f ${dev}p3
resize2fs ${dev}p3
#mount ${dev}p3 ${mp}
#exit_on_error "cant mount ${dev}p3 to ${mp}"
#tar -xf ${fw}/add_1.tar -C ${mp}/
#exit_on_error "cant untar ${fw}/add_1.tar to ${mp}/"
#tar -xf ${fw}/add_for_burn_sd.tar -C ${mp}/
#exit_on_error "cant untar ${fw}/add_for_burn_sd.tar to ${mp}/"
sync
#umount ${mp}
exit_on_error "cant umount ${mp}"
echo -e  "\033[92m\033[1mSuccess!\033[0m"
exit 0
read -p "Press any key to exit"

