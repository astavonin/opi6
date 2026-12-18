# 2.3. Method for burning Linux images to storage devices

based on Windows PC

Note that the Linux image referred to here specifically refers to Linux
distribution images such as Debian and Ubuntu downloaded from the Orange Pi
data download page .

If you are using an image of the Linux6.6 ACPI kernel, please update the BIOS
image according to the instructions in the section on burning BIOS firmware to SPI
Flash on the development board

### 2.3.1. Method of burning Linux images using Win32Diskimager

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
a. TF card startup ： A card reader is required to connect the TF card to the computer.
b. USB boot ： Usually, simply insert the USB flash drive into the computer.
c. NVMe SSD startup ： A hard drive enclosure similar to the one shown in the
figure below is needed to connect the SSD to the computer.
4) Then format the storage device.
a. You can use the SD Card Formatter software to format storage devices, and its
download link is:
https://www.sdcard.org/downloads/formatter/eula_windows/SDCardFormatterv5_WinEN.zip

b. After downloading, simply unzip and install it, and then open the software.

c. If the computer only has one storage device inserted, the " Select card " column
will display the drive letter corresponding to the storage device. If the computer
has multiple USB storage devices inserted, you can select the drive letter
corresponding to the storage device that needs to be burned through the
drop-down menu.


![p23](img/p023-3.jpg)


d. Then click on " Format ", a warning box will pop up before formatting, and
selecting " Yes (Y) " will start formatting.


![p24](img/p024-2.jpg)


e. After formatting the storage device, the message shown in the figure below will
pop up. Click OK to proceed.


![p24](img/p024-3.jpg)


5) Download the compressed file of the Linux operating system image that you want to
burn from the Orange Pi download page , and then use decompression software to
decompress it. In the decompressed file, the file ending with " .img " is the operating
system image file, which is usually several GB or larger in size.

6) The method of burning Linux images to storage devices using Win32Diskimager is
as follows:
a. The download page for Win32Diskimager is:
http://sourceforge.net/projects/win32diskimager/files/Archive/

b. After downloading, simply install it directly. The interface of Win32Diskimager
is shown below:
a) Firstly, select the path of the image file;
b) Then confirm that the drive letter of the storage device matches the one
displayed in the " Device " column;
c) Finally, click " Write " to start burning.


![p25](img/p025-2.jpg)


c. After the image writing is completed, click the " Exit " button to exit, and then
you can unplug the storage device and plug it into the development board to
start.
a) TF card startup: The TF card with the burned image needs to be inserted into
the TF card slot on the development board, located as follows:


![p25](img/p025-3.jpg)


b) USB boot: You need to insert the USB flash drive with the burned image
into the USB 3.0 Host, USB 2.0 Host, or USB-C interface of the
development board. Their locations are as follows:


![p25](img/p025-4.jpg)


c) NVMe SSD boot: You need to insert the burned image SSD into the M.2
interface of the M-Key on the development board. The development board
has two M.2 interfaces that can be connected to SSDs, both of which
support SSD boot system. Therefore, you can choose one of the two, and its
location is as follows:


![p26](img/p026-2.jpg)


Please note that after turning on the Type-C power, the system will not start
directly. You need to short press the power button on the development board to start
the system. The location of the power button is as follows:


![p26](img/p026-3.jpg)

