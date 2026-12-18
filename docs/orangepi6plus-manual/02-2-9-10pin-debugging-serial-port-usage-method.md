# 2.9. 10pin Debugging Serial Port Usage Method


### 2.9.1. 10Pin Debugging Serial Port Pin Instructions

The position of the 10pin debugging serial port pin on the development board is as
follows:


![p51](img/p051-3.jpg)

The definition of the serial port pin number for 10pin debugging is as follows:


![p52](img/p052-2.jpg)


The function of each pin in the 10pin debugging serial port can be found in the
following table. Generally speaking, normal use of the development board only
requires the use of the UART2 debugging serial port, and other debugging serial
ports do not need to be paid attention to and are basically not needed .
Default Pin function serial serial Pin function Default
function number number function
BIOS and UART2_TX 1 2 UART4_TX PM log
kernel logs UART2_RX 3 4 UART4_RX
GND 5 6 GND
Post code log UART6_TX 7 8 UART5_TX SE log
UART6_RX 9 10 UART5_RX

### 2.9.2. Connection instructions for debugging serial ports

corresponding to BIOS and kernel
1) Firstly, it is necessary to prepare a 3.3V USB to TTL module, and then plug one end
of the USB interface of the USB to TTL module into the USB interface of the computer.


![p52](img/p052-3.jpg)


2) The development board defaults to using UART2 to output BIOS and kernel logs. The
positions of the UART debugging serial GND, RXD, and TXD pins are shown in the
following figure:


![p53](img/p053-2.jpg)


3) The GND, TXD, and RXD pins of the USB to TTL module need to be connected to
the UART2 debugging serial port on the development board through DuPont wires.
a. Connect the GND of the USB to TTL module to the GND of the development
board
b. Connect the RX of the USB to TTL module to the UART2-TX pin on the
development board
c. Connect the TX of the USB to TTL module to the UART2-RX pin on the
development board

4) The schematic diagram of connecting a USB to TTL module to a computer and
Orange Pi development board is shown below


![p53](img/p053-3.jpg)


The TX and RX of the serial port need to be cross connected. If you don't want
to carefully distinguish the order of TX and RX, you can randomly connect the TX
and RX of the serial port first. If there is no output during testing, then switch the
order of TX and RX. This way, there will always be a correct order.

### 2.9.3. Ubuntu Platform Debugging Serial Port Usage Method

There are many serial debugging software that can be used under Linux, such
as Putty, Minicom, etc. Below is a demonstration of how to use Putty.
1) Firstly, insert the USB to TTL module into the USB interface of the Ubuntu computer.
If the USB to TTL module is recognized as connected properly, the corresponding device
node name can be seen in the /dev section of the Ubuntu PC. Remember this node name,
which will be used later when setting up the serial port software.

```console
test@test:~$ ls /dev/ttyUSB*
/dev/ttyUSB0
```


2) Then use the following command to install Putty on Ubuntu PC.

```console
test@test:~$ sudo apt-get update
test@test:~$ sudo apt-get install -y putty
```


3) Then run Putty, remember to add sudo privileges .

```console
test@test:~$ sudo putty
```


4) After executing the putty command, the following interface will pop up.


![p54](img/p054-2.jpg)


5) Then select the settings interface for the serial port.


![p55](img/p055-2.jpg)


6) Then set the parameters of the serial port.
a. Set Serial line to connect to to dev/ttyUSB0 (modify to the corresponding node
name, usually /dev/ttyUSB0 );
b. Set Speed(baud) to 115200 (baud rate of the serial port);
c. Set Flow control to None .


![p56](img/p056-2.jpg)


7) After completing the settings on the serial port interface, return to the Session
interface
a. First, select the Connection type as Serial .
b. Then click the Open button to connect to the serial port.


![p56](img/p056-3.jpg)


8) After starting the development board, you can see the system output Log information
from the opened serial port terminal


![p57](img/p057-2.jpg)


### 2.9.4. Instructions for Debugging Serial Ports on Windows Platform

There are many serial debugging software that can be used under Windows,
such as SecureCRT, MobaXterm, etc. Below is a demonstration of how to use
MobaXterm. This software has a free version and can be used without purchasing a
serial number.

1) Download MobaXterm.
a. The download link for MobaXterm is as follows:
https://mobaxterm.mobatek.net
b. After entering the MobaXterm download webpage, click GET XOBATERM
NOW! .


![p57](img/p057-3.jpg)

c. Then choose to download the Home version.


![p58](img/p058-2.jpg)


d. Then select the Portable version, and after downloading, there is no need to
install it. Simply open it and you can use it.


![p58](img/p058-3.jpg)


2) After downloading, use decompression software to extract the downloaded
compressed file to obtain the executable software of MobaXterm, and then double-click
to open it.


![p58](img/p058-4.jpg)


3) After opening the software, the steps to set up a serial port connection are as follows:
a. Open the session settings interface;
b. Select serial port type;
c. Select the port number for the serial port (choose the corresponding port number
according to the actual situation). If you cannot see the port number, please use
360 Driver Master to scan and install the driver for the USB to TTL serial port
chip;
d. Choose a baud rate of 115200 for the serial port;
e. Finally, click the " OK " button to complete the setup.


![p59](img/p059-2.jpg)


4) After clicking the " OK " button, you will enter the interface below. At this time, you
can start the development board and see the output information of the serial port


![p59](img/p059-3.jpg)

