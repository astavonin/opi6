# 2.8. Launch the Orange Pi development board


2) Insert the TF card, USB flash drive, or NVMe SSD that has burned the image into the
Orange Pi development board. Choose one of these three startup methods, and it is
recommended to use NVMe SSD for faster speed.

3) The development board has HDMI interface, DP interface, USB-C DP interface, and
eDP screen interface, and you can choose one of them to display the desktop of the
system.

4) Connect a USB mouse and keyboard to control the Orange Pi development board.

5) The development board has an Ethernet port that can be plugged into a network cable
to access the internet. You can also connect an RTL8852BE module to the M.2 E-key
interface to access the internet via Wi-Fi.

6) Connect a 20V 100W Type-C PD power supply as shown in the following figure to
the Type-C power interface to power the development board.


![p49](img/p049-2.jpg)


Many unstable phenomena during the system startup process are mostly caused
by power supply problems, so a reliable power adapter and cable are important. If
you notice continuous restarts during the startup process, please replace the power
supply or Type-C data cable and try again.
There are two Type-C interfaces on the development board, both of which
support supplying power to the board.


![p49](img/p049-3.jpg)

7) Then ensure that the power adapter's switch is turned on.

8) Then you need to short press the power button on the development board to
officially start it . The location of the power button is as follows:


![p50](img/p050-2.jpg)


9) During the system startup process of Linux 6.1 kernel, you can see the following three
device trees to choose from:


![p50](img/p050-3.jpg)


a. Default selection 0 OrangePi 6 Plus (Device Tree)
b. The three device trees have the same configuration except for some differences
in the 40pin configuration
c. The differences between the three device trees are as follows:
Device Tree Number Difference
0 40pin pins are set to GPIO function by default
1 Some of the 40pin pins are set to I2C2, I2C4, I2C5, UART1,
UART3, SPI1, and PWM5 by default, while other unused pins
are set to GPIO function by default
2 Some of the 40pin pins are set to I2C2, I2C4, I2C5, UART3,
SPI1, PWM5, and PWM3 by default, while other unused pins
are set to GPIO function by default
d. Please refer to the section on testing methods for GPIO, I2C, UART, SPI, and
PWM of the 40pin interface for detailed usage instructions.

10) During the system boot process of the Linux 6.6 kernel, only ACPI is the default
option.


![p51](img/p051-2.jpg)


11) If you want to view the system's output information by debugging the serial port,
please connect the development board to the computer using a serial port cable. For the
method of connecting the serial port, please refer to the instructions in the section on
using the 10pin debugging serial port .
