# 2.6. Method for burning BIOS images to storage devices

based on Linux system

Here we use the Linux system of the development board to demonstrate the
method of burning BIOS images to storage devices. The advantage of this method is
that there is no need to prepare another computer to burn BIOS images.
In addition, if the BIOS image is burned to a TF card, there is no need to
prepare a TF card reader. If the BIOS image is burned to an NVMe SSD, there is no
need to prepare an additional SSD hard drive box, as the TF card and SSD can be
directly plugged into the development board for use.

1) Ensure that the development board has burned the Linux system and can boot and
enter the system normally.

2) Download the BIOS image required for Linux from the download page of the
development board . The steps are as follows:
a. Open the data download page of the development board, the link is as follows:
http://www.orangepi.cn/html/hardWare/computerAndMicrocontrollers/service-and-
support/Orange-Pi-6-Plus.html
b. Then open the download link for BIOS.


![p37](img/p037-2.jpg)


c. here are multiple versions of BIOS firmware in the BIOS link. Please download
the BIOS image from the Linux_Bios folder.


![p37](img/p037-3.jpg)


d. The downloaded image file is shown below:
opi6plus_bios_image_for_linux_xxxxxxxx.img
e. After downloading the BIOS image, please upload it to the
/home/orangepi directory of the Linux system on the development board.

3) The development board supports three boot modes: TF card, USB, and NVMe SSD,
and can burn BIOS to any storage device.

4) Before burning the image, the storage device needs to be prepared first.
a. Burning BIOS image to TF card: The BIOS image is very small and does not
require the capacity of the TF card. The recommended transfer speed for the TF
card is class10 or above, and it is recommended to use TF cards from brands
such as SanDisk.
b. Burning BIOS image to USB drive: A USB drive needs to be prepared.
c. Burning BIOS image to NVMe SSD: A M-Key 2280 specification NVMe SSD
solid-state drive is required.

5) Then insert the storage device into the corresponding interface of the development
board.
a. Burning BIOS image to TF card: The TF card needs to be inserted into the TF
card slot on the development board. The location of the TF card slot is as
follows:


![p38](img/p038-2.jpg)


b. Burn BIOS image to USB drive: Simply insert the USB drive into the USB
interface of the development board.


![p38](img/p038-3.jpg)


d. Burning BIOS image to NVMe SSD: The SSD needs to be inserted into the M.2
interface of the M-Key on the development board. The development board has
two M.2 interfaces that can be connected to SSDs, so you can choose one of
them. Its location is shown below:


![p39](img/p039-2.jpg)


6) The method of burning a BIOS image to a storage device using the balenaEtcher
software is as follows:
The Ubuntu24.04 system currently cannot pre install the balenaEtcher software.
You can use the dd command introduced in step 7) to burn the BIOS image.
a. Open the balenaEtcher software on the Linux system desktop of the development
board:
a) The method to open Debian12 is as follows


![p39](img/p039-3.jpg)


b. The interface displayed after opening balenaEtcher is shown in the following
figure:


![p40](img/p040-2.jpg)


c. The specific steps for burning BIOS images using balenaEtcher are as follows:
a) Select the path of the BIOS image file to burn, which we previously placed
in /home/orangepi
b) Then select the drive letter corresponding to the TF card, USB flash drive,
or SSD storage device;
c) Finally, click Flash to start burning the BIOS image to the storage device.


![p40](img/p040-3.jpg)


d) Then enter the password for the Linux system on the development board to
officially start burning. If the password is not changed, it defaults to
orangepi .


![p41](img/p041-2.jpg)


e) After the BIOS image is burned, balenaEtcher defaults to verifying the
image burned to the storage device to ensure that there are no issues during
the burning process. As shown in the following figure, a green progress bar
indicates that the image has been burned and balenaEtcher is verifying the
burned image.


![p41](img/p041-3.jpg)


f) After successful burning, the display interface of balenaEtcher is shown in
the following figure. If a green indicator icon is displayed, it indicates that
the image burning is successful, and you can exit balenaEtcher at this time.


![p42](img/p042-2.jpg)


7) The method of burning BIOS images to storage devices using the dd command is as
follows:
a. Use the fdisk -l command to view the device file name corresponding to the
storage device.
a) TF cards and USB drives will print outputs similar to the following, such as
/dev/sda or /dev/sdb. Please refer to what you actually see.

```console
orangepi@orangepi:~$ sudo fdisk -l
......
Disk /dev/sda: 58.59 GiB, 62914560000 bytes, 122880000 sectors
Disk model: F372
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: dos
Disk identifier: 0x762ca2a7
```


Device Boot Start End Sectors Size Id Type
/dev/sda1 * 2048 204799 202752 99M c W95 FAT32 (LBA)
b) SSD 会 SSD will print output similar to the following, such as
/dev/nvme0n1 or /dev/nvme1n1 . Please refer to what you actually see.
Disk /dev/nvme0n1: 476.94 GiB, 512110190592 bytes, 1000215216 sectors
Disk model: KINGSTON OM8SEP4512Q-A0
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: gpt
Disk identifier: 1E957874-2AE1-4E6B-B6CA-85C187AA3D4C

Device Start End Sectors Size Type
/dev/nvme0n1p1 20480 430079 409600 200M EFI System
/dev/nvme0n1p2 430080 990183423 989753344 472G Linux filesystem
b. Confirm that the BIOS image has been uploaded to the /home/orangepi/
directory on the development board Linux system:

```console
orangepi@orangepi:~$ ls *.img
opi6plus_bios_image_for_linux_xxxxxxxx.img
```

c. Then use the following command to burn the BIOS image to the storage device.
a) The command for TF card or USB drive is as follows. Please note that the
sda in the following command is only an example. Please replace it with the
actual device name corresponding to the storage device. Please replace
opi6plus_bios*.img with the actual BIOS image name.

```console
orangepi@orangepi:~$ sudo dd bs=1M if=opi6plus_bios*.img of=/dev/ sda
```

b) The command for SSD is as follows. Please note that nvme0n1 in the
following command is only an example. Please replace it with the actual
device name corresponding to the storage device. Please replace
opi6plus_bios*.img with the actual BIOS image name.

```console
orangepi@orangepi:~$ sudo dd bs=1M if=opi6plus_bios*.img of=/dev/ nvme0n1
```


8) After the burning is completed, the storage device does not need to be unplugged and
can be directly placed on the development board. Then, please follow the instructions in
the section on burning BIOS firmware to SPI Flash on the development board to
burn BIOS firmware to SPI Flash on the development board.
