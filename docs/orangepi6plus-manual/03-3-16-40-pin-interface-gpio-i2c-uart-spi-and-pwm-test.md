# 3.16. 40 Pin Interface GPIO, I2C, UART, SPI and PWM Test

Methods

### 3.16.1. 40 Pin GPIO Test Method

1) Before testing GPIO ：
a. Systems with a Linux 6.1 kernel need to ensure that device tree 0 is used during
startup.


![p137](img/p137-2.jpg)


b. For Linux 6.6 kernel systems using ACPI, ensure that the BIOS version
displayed using the `dmidecode` command is v1.0_for_opi6plus_linux . If
incorrect, please refer to the section on " How to Flash the BIOS Firmware to
the Development Board's SPI Flash " to update the BIOS firmware.

```console
orangepi@orangepi:~$ sudo dmidecode -s bios-version
v1.0_for_opi6plus_linux
```


2) The GPIO pin diagram is shown below. If the kernel uses device tree, please refer to
the DT GPIO Number column for GPIO numbers. If the kernel uses ACPI, please refer
to the ACPI GPIO Number column for GPIO numbers.


![p138](img/p138-2.jpg)


3) The /sys/class/gpio interface can be used to control the high and low levels of the
GPIO output. For example, the test method for GPIO056 is shown below, and the same
applies to other GPIOs.
a. Switch to the root user first.

```console
orangepi@orangepi:~$ sudo -i
```

b. As can be seen from the GPIO specification table
a) In the device tree used by the Linux 6.1 kernel, the DT GPIO number
corresponding to GPIO056 is 65.


![p138](img/p138-3.jpg)


b) The ACPI used by the Linux 6.6 kernel, GPIO056, corresponds to ACPI
GPIO number 13.


![p138](img/p138-4.jpg)


c. Then use the following command to export GPIO056. The command is as
follows:
a) Linux6.1 ：

```console
root@orangepi:~# echo 65 > /sys/class/gpio/export
```

b) Linux6.6 ACPI ：

```console
root@orangepi:~# echo 13 > /sys/class/gpio/export
```

d. Then set GPIO056 to output mode.
a) Linux6.1 ：

```console
root@orangepi:~# echo out > /sys/class/gpio/gpio65/direction
```

b) Linux6.6 ACPI ：

```console
root@orangepi:~# echo out > /sys/class/gpio/gpio13/direction
```

e. Then use the following command to set the high level of GPIO056.
a) Linux6.1 ：

```console
root@orangepi:~# echo 1 > /sys/class/gpio/gpio65/value
```

b) Linux6.6 ACPI ：

```console
root@orangepi:~# echo 1 > /sys/class/gpio/gpio13/value
```

f. Then you can use the following command to set the GPIO056 to low level.
a) Linux6.1 ：

```console
root@orangepi:~# echo 0 > /sys/class/gpio/gpio65/value
```

b) Linux6.6 ACPI ：

```console
root@orangepi:~# echo 0 > /sys/class/gpio/gpio13/value
```


4) The Linux system comes pre-installed with a blink_gpio.sh script, which can be used
to quickly test the function of GPIO port outputting high and low levels.
a. The path to the blink_gpio.sh script is as follows:

```console
orangepi@orangepi:~$ which blink_gpio.sh
/usr/bin/blink_gpio.sh
```

b. The usage of the blink_gpio.sh script is as follows: simply add the GPIO
number corresponding to the pin to be tested after the blink_gpio.sh script .
Multiple GPIO numbers can be added at the same time, and the script will cycle
through turning on and off the GPIO ports corresponding to all the pins that need
to be controlled.

```console
orangepi@orangepi:~$ sudo blink_gpio.sh
Usage: /usr/bin/blink_gpio.sh gpio_number1 [gpio_number2 ... gpio_numberN]
```

c. For example, the testing method for GPIO056 is as follows:
a) Linux6.1 ：

```console
orangepi@orangepi:~$ sudo blink_gpio.sh 65
```

b) Linux6.6 ACPI ：

```console
orangepi@orangepi:~$ sudo blink_gpio.sh 13
```

c) After running the above command, use a multimeter to test the pin
corresponding to GPIO056. You can see that the voltage value will cycle
between 0 and 3.3V.
d. The following command can cycle all GPIO values ​ ​ between 0 and 3.3V.
a) Linux6.1 ：

```console
orangepi@orangepi:~$ sudo blink_gpio.sh 65 64 106 32 33 108 17 14 18 57 37 \
40 41 66 69 114 115 34 109 35 36 15 16 56 38 39 70 71
```

b) Linux6.6 ACPI ：

```console
orangepi@orangepi:~$ sudo blink_gpio.sh 4 5 12 13 14 17 18 19 54 56 57 62 \
63 127 128 129 130 131 155 156 157 158 159 160 161 162 163 164
```


### 3.16.2. 40 Pin Interface SPI Test Method

1) Before testing SPI ：
a. Systems with the Linux 6.1 kernel need to ensure that device tree 1 is used
during startup. If the default device tree 0 is being used, please reboot the system
to switch to device tree 1 before continuing testing.


![p140](img/p140-2.jpg)


b. For Linux 6.6 kernel systems using ACPI, ensure that the BIOS version
displayed using the ` dmidecode ` command is v1.0_for_opi6plus_linux_40pin .
If incorrect, please refer to the section on " How to Flash BIOS Firmware to
the Development Board's SPI Flash " to update the BIOS firmware.

```console
orangepi@orangepi:~$ sudo dmidecode -s bios-version
v1.0_for_opi6plus_linux_40pin
```


2) As can be seen from the table below, the available SPI controller in the development
board's 40-pin is SPI1.


![p141](img/p141-2.jpg)


3) Enter the system and check whether there is a device node spidev0.x in the Linux
system. If it exists, it means that SPI has been set up and can be used directly.

```console
orangepi@orangepi:~$ ls /dev/spidev*
/dev/spidev0.0 /dev/spidev0.1
```


4) Without shorting the MOSI and MISO pins of SPI1, the output of running spidev_test
is shown below. You can see that the TX and RX data are inconsistent.

```console
orangepi@orangepi:~$ sudo spidev_test -v -D /dev/spidev0.0
spi mode: 0x0
bits per word: 8
max speed: 500000 Hz (500 KHz)
TX | F1 F2 F3 F4 F5 F6 40 00 00 00 00 95 F7 F8 F9 FA FB FC FD 11 12 13 14 15 16 17 18 19 20 21 F0 0D |......@..................... !..|
RX | FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF FF |................................|
```


5) Then short the MOSI and MISO pins of SPI1 and run spidev_test again. The output is
as follows. You can see that the sent and received data are the same, indicating that the
SPI loopback test is normal.

```console
orangepi@orangepi:~$ sudo spidev_test -v -D /dev/spidev0.0
spi mode: 0x0
bits per word: 8
max speed: 500000 Hz (500 KHz)
TX | F1 F2 F3 F4 F5 F6 40 00 00 00 00 95 F7 F8 F9 FA FB FC FD 11 12 13 14 15 16 17 18 19 20 21 F0 0D |......@..................... !..|
RX | F1 F2 F3 F4 F5 F6 40 00 00 00 00 95 F7 F8 F9 FA FB FC FD 11 12 13 14 15 16 17 18 19 20 21 F0 0D |......@..................... !..|
```


### 3.16.3. 40-pin I2C interface test method

1) Before testing I2C ：
a. Systems with the Linux 6.1 kernel need to ensure that device tree 1 is used
during startup. If the default device tree 0 is being used, please reboot the system
to switch to device tree 1 before continuing testing.


![p142](img/p142-2.jpg)


b. For Linux 6.6 kernel systems using ACPI, ensure that the BIOS version
displayed using the ` dmidecode ` command is v1.0_for_opi6plus_linux_40pin .
If incorrect, please refer to the section on " How to Flash BIOS Firmware to
the Development Board's SPI Flash " to update the BIOS firmware.

```console
orangepi@orangepi:~$ sudo dmidecode -s bios-version
v1.0_for_opi6plus_linux_40pin
```


2) As can be seen from the table below, the available I2C buses in the 40-pin of the
development board are i2c2, i2c4, and i2c5, totaling 3 groups of I2C buses.


![p142](img/p142-3.jpg)


3) After entering the Linux system, first confirm the correspondence between the i2c
controller and the device node name in /dev. The output of the i2cdetect -l command
shows:
a. 0x04030000 represents the I2C2 controller, corresponding to /dev/i2c-2
b. 0x04050000 represents the I2C4 controller, corresponding to /dev/i2c-4
c. 0x04060000 represents the I2C5 controller, corresponding to /dev/i2c-5

```console
orangepi@orangepi:~$ sudo i2cdetect -l
i2c-0 i2c Cadence I2C at 04010000 I2C adapter
i2c-1 i2c Cadence I2C at 04020000 I2C adapter
i2c-2 i2c Cadence I2C at 04030000 I2C adapter
i2c-3 i2c Cadence I2C at 04040000 I2C adapter
i2c-4 i2c Cadence I2C at 04050000 I2C adapter
i2c-5 i2c Cadence I2C at 04060000 I2C adapter
......
```


4) Then connect an I2C device to the I2C pins corresponding to the 40-pin interface. The
corresponding pins of the three I2C buses in the 40-pin interface are shown in the
following table:
I2C bus SDA correspond SCL correspond
40Pin 40Pin
I2C2 Pin 3 Pin 5
I2C4 Pin 40 Pin 38
I2C5 Pin 27 Pin 28

5) Then use the i2cdetect -y command. If the address of the connected i2c device can be
detected, it means that i2c can be used normally.

```console
orangepi@orangepi:~$ sudo i2cdetect -y -r 2 #i2c2 commands
orangepi@orangepi:~$ sudo i2cdetect -y -r 4 #i2c4commands
orangepi@orangepi:~$ sudo i2cdetect -y -r 5 #i2c5commands
```



![p143](img/p143-2.jpg)


### 3.16.4. 40 Pin Interface UART Test Method

1) Before testing UART ：
a. Systems with the Linux 6.1 kernel need to ensure that device tree 1 is used
during startup. If the default device tree 0 is being used, please reboot the system
to switch to device tree 1 before continuing testing.


![p144](img/p144-2.jpg)


b. For Linux 6.6 kernel systems using ACPI, ensure that the BIOS version
displayed using the ` dmidecode ` command is v1.0_for_opi6plus_linux_40pin .
If incorrect, please refer to the section on " How to Flash BIOS Firmware to
the Development Board's SPI Flash " to update the BIOS firmware.

```console
orangepi@orangepi:~$ sudo dmidecode -s bios-version
v1.0_for_opi6plus_linux_40pin
```


2) As can be seen from the table below, the available UARTs in the development board's
40-pin are UART1 and UART3, a total of two UART buses.


![p144](img/p144-3.jpg)


3) After entering the Linux system ：
a. The output of ls /sys/class/tty/ttyAMA* -l on a Linux 6.1 kernel system can be
used to determine the system's behavior. ：
a) 0x40c0000 correspond uart1 ， correspond /dev/ttyAMA1
b) 0x40e0000 correspond uart3 ， correspond /dev/ttyAMA3

```console
orangepi@orangepi:~$ ls /dev/ttyAMA*
/dev/ttyAMA1 /dev/ttyAMA2 /dev/ttyAMA3
orangepi@orangepi:~$ ls /sys/class/tty/ttyAMA* -l
```



![p144](img/p144-4.jpg)


b. The output of sudo dmesg | grep "ttyAMA. at` on a Linux 6.6 ACPI kernel
system indicates that... ：
a) 0x40c0000 correspond uart1 ， correspond /dev/ttyAMA1
b) 0x40e0000 correspond uart3 ， correspond /dev/ttyAMA3

```console
orangepi@orangepi:~$ ls /dev/ttyAMA*
/dev/ttyAMA0 /dev/ttyAMA1 /dev/ttyAMA2 /dev/ttyAMA3
orangepi@orangepi:~$ sudo dmesg | grep "ttyAMA. at"
```



![p145](img/p145-2.jpg)


4) Then start testing the UART interface. First, use a Dupont line to short-circuit the rx
and tx pins of the UART interface to be tested. The corresponding pins of the two groups
of UART buses in the 40-pin are shown in the following table
UART bus RX correspond TX correspond
40Pin 40Pin
UART1 Pin 16 Pin 15
UART3 Pin 10 Pin 8

5) Use the serial command to test the loopback function of the serial port as shown
below. If you can see that the read and write contents are consistent, it means that the
serial port function is normal.
a. The test of uart1 is as follows ：

```console
orangepi@orangepi:~$ sudo serial /dev/ttyAMA1
W: Hello, Serial Port!
R: Hello, Serial Port!
```

b. The test of uart3 is as follows ：

```console
orangepi@orangepi:~$ sudo serial /dev/ttyAMA3
W: Hello, Serial Port!
R: Hello, Serial Port!
```


### 3.16.5. Testing method for 40-pin interface PWM

1) Before testing PWM ：
a. Systems with the Linux 6.1 kernel need to ensure that device tree 2 is used
during startup. If the default device tree 0 is being used, please reboot the system
to switch to device tree 2 before continuing testing.


![p146](img/p146-2.jpg)


b. On a Linux 6.6 kernel system running ACPI, if the BIOS version shown by the
dmidecode command is v1.0_for_opi6plus_linux , then PWM3 and PWM5 on
the 40-pin connector will be unusable. Please refer to the section on " How to
Flash BIOS Firmware to the Development Board's SPI Flash " to update the
BIOS firmware.

```console
orangepi@orangepi:~$ sudo dmidecode -s bios-version
v1.0_for_opi6plus_linux
```

c. In a Linux 6.6 kernel system with ACPI, if the BIOS version shown by the
dmidecode command is v1.0_for_opi6plus_linux_40pin , then only PWM5 can
be used.

```console
orangepi@orangepi:~$ sudo dmidecode -s bios-version
v1.0_for_opi6plus_linux_40pin
```

d. In a Linux 6.6 kernel system running ACPI, if the BIOS version shown by the
dmidecode command is v1.0_for_opi6plus_linux_40pin_pwm , then both
PWM3 and PWM5 can be used.

```console
orangepi@orangepi:~$ sudo dmidecode -s bios-version
v1.0_for_opi6plus_linux_40pin_pwm
```


2) As can be seen from the table below, the available PWMs in the 40-pin of the
development board are PWM3 and PWM5, a total of 2 PWMs.


![p146](img/p146-3.jpg)

3) The corresponding pins of PWM in 40Pin are shown in the following table.
PWM bus correspond 40Pin
PWM3 Pin 15
PWM5 Pin 7

4) After entering the Linux system ：
a. The system of Linux 6.1 kernel can be seen from the output of ls
/sys/class/pwm/pwmchip* -l ：
a) 0x4113000 correspond PWM3 ， The corresponding PWM chip is PWM chip
1.
b) 0x4115000 correspond PWM5 ， The corresponding PWM chip is PWM
chip2

```console
orangepi@orangepi:~$ ls /sys/class/pwm
pwmchip0 pwmchip1 pwmchip2 pwmchip3
orangepi@orangepi:~$ ls /sys/class/pwm/pwmchip* -l
```



![p147](img/p147-2.jpg)


b. The output of the following command shows that the Linux 6.6 ACPI kernel
system ：
a) acpi:CIXH2011:3 correspond PWM3 ， correspond pwmchip is pwmchip1
b) acpi:CIXH2011:5 correspond PWM5 ， correspond pwmchip is pwmchip2

```console
orangepi@orangepi:~$ ls /sys/class/pwm
pwmchip0 pwmchip1 pwmchip2
orangepi@orangepi:~$ sudo cat /sys/class/pwm/pwmchip0/device/modalias
acpi:CIXH2011:0
orangepi@orangepi:~$ sudo cat /sys/class/pwm/pwmchip1/device/modalias
acpi:CIXH2011:3
orangepi@orangepi:~$ sudo cat /sys/class/pwm/pwmchip2/device/modalias
acpi:CIXH2011:5
```


5) Then use the following command to make pwm output a 50Hz square wave.
a. The test command for PWM3 is as follows ：

```console
orangepi@orangepi:~$ sudo -i
root@orangepi:~# echo 0 > /sys/class/pwm/pwmchip1/export
root@orangepi:~# echo 20000 > /sys/class/pwm/pwmchip1/pwm0/period
root@orangepi:~# echo 10000 > /sys/class/pwm/pwmchip1/pwm0/duty_cycle
root@orangepi:~# echo 1 > /sys/class/pwm/pwmchip1/pwm0/enable
```

b. The test command for PWM5 is as follows ：

```console
orangepi@orangepi:~$ sudo -i
root@orangepi:~# echo 0 > /sys/class/pwm/pwmchip2/export
root@orangepi:~# echo 20000 > /sys/class/pwm/pwmchip2/pwm0/period
root@orangepi:~# echo 10000 > /sys/class/pwm/pwmchip2/pwm0/duty_cycle
root@orangepi:~# echo 1 > /sys/class/pwm/pwmchip2/pwm0/enable
```



![p148](img/p148-2.jpg)

