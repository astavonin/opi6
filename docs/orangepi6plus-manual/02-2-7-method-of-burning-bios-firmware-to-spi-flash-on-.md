# 2.7. Method of burning BIOS firmware to SPI Flash on the

development board

1) Please prepare the storage device for burning the BIOS firmware to the SPI Flash
according to the instructions in the section "Method for Burning BIOS Image to
Storage Device Based on Windows PC" or "Method for Burning BIOS Image to
Storage Device Based on Linux System" , and then insert the storage device into the
corresponding position of the development board.

2) There are several methods to control the BIOS interface, please choose one of them:
a. By debugging the serial port: Please ensure that the debugging serial port of the
development board can be used normally. For the usage method of debugging
the serial port, please refer to the instructions in the "10pin Debugging Serial
Port Usage" section.
b. Through the Edp screen: It is necessary to connect the Edp screen and keyboard.

3) After powering on the development board, pressing the F2 or ESC shortcut keys on
the keyboard can enter the BIOS control interface, as shown in the following figure:


![p44](img/p044-2.jpg)


4) Then use the directional keys on the keyboard to select Boot Manager .


![p44](img/p044-3.jpg)

5) After pressing enter, you will enter the interface below, and then please select UEFI
Sehll .


![p45](img/p045-2.jpg)


6) After waiting for 5 seconds, it will enter the UEFI Shell interface.


![p45](img/p045-3.jpg)


7) Then enter the file system name after Shell> to enter the file system of the storage
device where the BIOS image was burned, such as fs0: or fs1 .
a. If the development board only inserts a storage device that has burned BIOS
images and does not insert any other system disks, then only one fs0 will be
seen.
b. If the development board is inserted with a storage device that has burned BIOS
images and a Linux system disk, you will see an fs0 and an fs1 . If you can't
distinguish which fs is the storage device that burned the BIOS image, you can
try them all. If you can see the fs in the bios_flash and EFI folders in the file
system using the ls command, it is correct.
a) First, enter fs0: : or fs1: after Shell> , be sure to use lowercase. 在 Shell>
Shell> fs1:
b) After entering the file system, if you use the ls command to see the
bios_flash and EFI folders, it indicates that the fs entered is correct.
FS1:\> ls
Directory of: FS1:\
10/23/2025 01:06 <DIR> 512 bios_flash
10/23/2025 01:06 <DIR> 512 EFI
0 File(s) 0 bytes
2 Dir(s)
FS1:\>

8) Then enter the bios_flash directory.
FS0:\> cd bios_flash

9) There are three BIOS firmware stored in bios_flash , and their differences are:
FS1:\bios_flash\> ls
Directory of: FS1:\bios_flash\
10/23/2025 01:06 <DIR> 512 .
10/23/2025 01:06 <DIR> 0 ..
10/23/2025 01:06 6,288,062 bios_40pin_pwm_v1.0.bin
10/23/2025 01:06 6,288,062 bios_40pin_v1.0.bin
10/23/2025 01:06 6,288,062 bios_v1.0.bin
10/23/2025 01:06 434,176 FlashUpdate.efi
10/23/2025 01:06 33 flash_bios.nsh
5 File(s) 19,298,395 bytes
2 Dir(s)
FS1:\bios_flash\>
a. The three BIOS firmware configurations are the same except for some
differences in the configuration of the ACPI 40pin. If the kernel uses a device
tree, then there is no difference between the three types of BIOS.
b. The differences between the three BIOS firmware ACPI configurations are as
follows:
BIOS firmware Differences in ACPI Configuration
bios_v1.0.bin 40pin pins are set to GPIO function by default
bios_40pin_v1.0.bin Some of the 40pin pins are set to I2C2, I2C4, I2C5, UART1,
UART3, SPI1, and PWM5 by default, while other unused
pins are set to GPIO function by default
bios_40pin_pwm_v1.0.bin Some of the 40pin pins are set to I2C2, I2C4, I2C5, UART3,
SPI1, PWM5, and PWM3 by default, while other unused
pins are set to GPIO function by default
c. Please refer to the section on testing methods for GPIO, I2C, UART, SPI, and
PWM of the 40pin interface for detailed usage instructions.

10) Then please enter the following command to start burning BIOS firmware into the
SPI Flash of the development board:
a. The command to burn bios_v1.0.bin is as follows:
FS1:\bios_flash\> FlashUpdate.efi -f bios_v1.0.bin
b. The command to burn bios_40pin_v1.0.bin is as follows:
FS1:\bios_flash\> FlashUpdate.efi -f bios_40pin_v1.0.bin
c. The command to burn bios_40pin_pwm_v1.0.bin is as follows:
FS1:\bios_flash\> FlashUpdate.efi -f bios_40pin_pwm_v1.0.bin

11) The process of burning BIOS firmware is as follows:


![p47](img/p047-2.jpg)


12) After burning is completed, the BIOS will automatically reset and start.


![p48](img/p048-2.jpg)


13) After burning, you can check the BIOS firmware version printed in the BIOS boot
log to confirm if the burning is correct:
a. The printing of the bios_v1.0.bin firmware is as follows:


![p48](img/p048-3.jpg)


b. The printing of the bios_40pin_v1.0.bin firmware is as follows:


![p48](img/p048-4.jpg)


c. The printing of the bios_40pin_pwm_v1.0.bin firmware is as follows:


![p48](img/p048-5.jpg)

