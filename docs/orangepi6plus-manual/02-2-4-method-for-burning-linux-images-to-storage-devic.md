# 2.4. Method for burning Linux images to storage devices

based on Ubuntu PC

Note that the Linux image referred to here specifically refers to Linux
distribution images such as Debian and Ubuntu downloaded from the Orange Pi
data download page , while Ubuntu PC refers to a personal computer with the
Ubuntu system installed.

1) The development board supports three boot modes: TF card, USB, and NVMe SSD.
We recommend burning the system onto an NVMe SSD for faster startup and better user
experience.
2) Before burning the image, the storage device needs to be prepared first.
a. TF card startup: A 32GB or larger TF card is required, and the transmission
speed of the TF card must be at or above class10 . It is recommended to use TF
cards from brands such as SanDisk.
b. USB boot: A USB flash drive is required, and it is recommended to use a
USB3.0 interface USB flash drive for faster speed.
c. NVMe SSD boot: A M-Key 2280 specification NVMe SSD solid state drive is
required, and the PCIe interface specification for the M.2 slot on the
development board is PCIe4.0x4. PCIe3.0 SSDs can also be used.

3) Then insert the storage device into the computer.
a. TF card startup: A card reader is required to connect the TF card to the computer.
b. USB boot: Generally, simply insert the USB drive into the computer.
c. NVMe SSD boot: A hard drive enclosure similar to the one shown in the figure
below is required to connect the SSD to the computer.

4) Download the compressed file of the Linux operating system image that you want to
burn from the Orange Pi's information download page , as well as the verification and
files for the compressed file.

5) You can first use the sha256sum -c *.sha command to calculate if the checksum is
correct. If it prompts OK , it means that the downloaded image is correct and can be
safely burned to the storage device. If it prompts FAILED , it means that the downloaded
image has a problem and you should try downloading it again.

```console
test@test:~$ sha256sum -c *.sha
Orangepi6plus_1.0.2_debian_bookworm_desktop_gnome_linux6.1.44.img.xz: OK
```


6) Then use decompression software to decompress the compressed image file. In the
decompressed file, the file ending with " .img " is the operating system image file, which
is usually several GB or larger in size. balenaEtcher software burning can skip this
step .
a. The decompression command for the compressed file ending in xz is as follows:

```console
test@test:~$ xz -dx Orangepi6plus_1.0.2_debian_bookworm_desktop_gnome_linux6.1.44.xz
test@test:~$ ls Orangepi6plus_1.0.2_debian_bookworm_desktop_gnome_linux6.1.44.*
Orangepi6plus_1.0.2_debian_bookworm_desktop_gnome_linux6.1.44.xz
Orangepi6plus_1.0.2_debian_bookworm_desktop_gnome_linux6.1.44.img #image file
```


7) Download the balenaEtcher software from the following link:
https://www.balena.io/etcher/

8) After entering the balenaEtcher download page, clicking the green download button
will jump to the software download location.


![p28](img/p028-2.jpg)


9) Then choose to download the Linux version of the software.


![p28](img/p028-3.jpg)


10) The downloaded balenaEtcher software package is shown below:
balenaEtcher-linux-x64-2.1.4.zip

11) Then use the following command to decompress the zip file of balenaEtcher. After
decompression, an additional folder named balenaEtcher-linux-x64 will be created.

```console
test@test:~$ unzip balenaEtcher-linux-x64-2.1.4.zip
test@test:~$ ls
balenaEtcher-linux-x64 balenaEtcher-linux-x64-2.1.4.zip
```


12) Then, in the Ubuntu desktop, enter the balenaEtcher-linux-x64 folder, and
double-click balena-etcher to open the balanaEtcher burning program.


![p29](img/p029-2.jpg)


13) The interface displayed after opening balenaEtcher is shown in the following figure:


![p29](img/p029-3.jpg)


14) The specific steps for burning a Linux image using balenaEtcher are as follows:
a. Firstly, select the path of the Linux image file to be burned;
b. Then select the drive letter corresponding to the storage device;
c. Finally, clicking Flash will start burning the Linux image to the storage device.


![p30](img/p030-2.jpg)


15) The interface displayed during the process of burning a Linux image by balenaEtcher
is shown in the following figure. In addition, a purple progress bar indicates that the
Linux image is being burned to the storage device.


![p30](img/p030-3.jpg)


16) After the Linux image is burned, balenaEtcher will also verify the image burned to
the storage device by default to ensure that there are no problems during the burning
process. As shown in the following figure, a green progress bar indicates that the image
has been burned and balenaEtcher is verifying the burned image.


![p31](img/p031-2.jpg)


17) After successful burning, the display interface of balenaEtcher is shown in the
following figure. If a green indicator icon is displayed, it indicates that the image burning
is successful. At this time, you can exit balenaEtcher, then unplug the storage device and
insert it into the development board for use.


![p31](img/p031-3.jpg)


18) The way to insert different types of storage devices into the development board is as
follows:
a. TF card startup: The TF card with the burned image needs to be inserted into the
TF card slot on the development board, located as follows:


![p32](img/p032-2.jpg)


b. USB boot: You need to insert the USB flash drive with the burned image into the
USB3.0 Host, USB2.0 Host, or USB-C interface of the development board.
Their locations are as follows:


![p32](img/p032-3.jpg)


c. NVMe SSD boot: You need to insert the burned image SSD into the M.2
interface of the M-Key on the development board. The development board has
two M.2 interfaces that can be connected to SSD, both of which support SSD
boot system. Therefore, you can choose one of the two, and its location is as
follows:


![p32](img/p032-4.jpg)


Please note that after turning on the Type-C power, the system will not start
directly. You need to short press the power button on the development board to start
the system. The location of the power button is as follows:


![p33](img/p033-2.jpg)

