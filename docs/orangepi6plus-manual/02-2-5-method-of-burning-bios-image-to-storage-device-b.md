# 2.5. Method of burning BIOS image to storage device based

on Windows PC

1) Download the BIOS image required for Linux from the download page of the
development board . The steps are as follows:
a. Open the data download page of the development board, the link is as follows:
http://www.orangepi.cn/html/hardWare/computerAndMicrocontrollers/service-and-
support/Orange-Pi-6-Plus.html
b. Then open the download link for BIOS.


![p33](img/p033-3.jpg)


c. There are multiple versions of BIOS firmware in the BIOS link. Please
download the BIOS image from the Linux_Bios folder.


![p34](img/p034-2.jpg)


d. The downloaded image file is shown below:
opi6plus_bios_image_for_linux_xxxxxxxx.img

2) The development board supports three boot modes: TF card, USB, and NVMe SSD,
and can burn BIOS to any storage device.

3) Before burning the image, the storage device needs to be prepared first.
a. TF card startup: The BIOS image is very small and there is no requirement for
the capacity of the TF card. The recommended transfer speed for the TF card is
class10 or above, and it is recommended to use TF cards from brands such as
SanDisk.
b. USB boot: A USB flash drive is required.
c. NVMe SSD boot: A M-Key 2280 specification NVMe SSD solid state drive is
required.

4) Then insert the storage device into the computer.
a. TF card startup: A card reader is required to connect the TF card to the computer.
b. USB boot: Generally, simply insert the USB drive into the computer.
c. NVMe SSD boot: A hard drive enclosure similar to the one shown in the figure
below is required to connect the SSD to the computer.
5) The method of burning BIOS images to storage devices using Win32Diskimager is
as follows:
a. The download page for Win32Diskimager is:
http://sourceforge.net/projects/win32diskimager/files/Archive/

b. After downloading, simply install it directly. The interface of Win32Diskimager
is shown below:
a) Firstly, select the path of the BIOS image file;
b) Then confirm that the drive letter of the storage device matches the one
displayed in the " Device " column;
c) Finally, click " Write " to start burning.


![p35](img/p035-2.jpg)


c. After the image writing is completed, click the " Exit " button to exit, and then
you can unplug the storage device and plug it into the development board to
start.
a) TF card startup: The TF card with the burned image needs to be inserted into
the TF card slot on the development board, located as follows:


![p35](img/p035-3.jpg)


b) USB boot: You need to insert the USB flash drive with the burned image
into the USB3.0 Host, USB2.0 Host, or USB-C interface of the development
board. Their locations are as follows:


![p36](img/p036-2.jpg)


c) NVMe SSD boot: You need to insert the burned image SSD into the M.2
interface of the M-Key on the development board. The development board
has two M.2 interfaces that can be connected to SSDs, both of which
support SSD boot system. Therefore, you can choose one of the two, and its
location is as follows:


![p36](img/p036-3.jpg)


6) Then please follow the instructions in the section on burning BIOS firmware to SPI
Flash on the development board to burn BIOS firmware to SPI Flash on the
development board.
