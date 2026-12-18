# 3.41. Instructions for using battery powered development

board

1) The schematic diagram of the battery mount on the development board is shown
below:


![p256](img/p256-2.jpg)


2) If shown in the following figure, the pin where the white dot silk screen is located on
the development board corresponds to pin1 on the schematic.

3) The currently tested usable batteries are as follows:
4) The detailed parameters of the battery are as follows:


![p257](img/p257-2.jpg)


5) The method of inserting the battery into the development board is as follows. If the
battery is connected in the wrong direction, it may burn out the battery and the
development board, so be sure to determine the direction before connecting the
battery .


![p257](img/p257-3.jpg)


6) When the battery is still charged, when the battery is connected to the development
board and the power button is pressed to turn it on, the red LED light on the development
board will remain on. When the development board is connected to a Type-C power
supply to charge the battery, the red LED light will flash.


![p258](img/p258-2.jpg)


7) The method to check battery capacity is as follows:
a. You can check the remaining capacity of the battery in the upper right corner of
the desktop.


![p258](img/p258-3.jpg)


b. The command to check the battery capacity on the Linux6.1 kernel system in the
command line is as follows:

```console
orangepi@orangepi:~$ sudo cat /sys/class/power_supply/battery/capacity
94
```

c. The command to check the battery capacity in the command line for Linux6.6
ACPI kernel system is as follows:

```console
orangepi@orangepi:~$ sudo cat /sys/class/power_supply/BAT0/capacity
93
```


8) The method to check the battery charging status is as follows:
a. You can check the charging status of the battery in the upper right corner of the
desktop.


![p259](img/p259-2.jpg)


b. The method to check the battery charging status in Linux6.1 on the command
line is as follows:

```console
orangepi@orangepi:~$ sudo cat /sys/class/power_supply/battery/status
Charging
```

c. The method to check the battery charging status in the command line for
Linux6.6 ACPI is as follows:

```console
orangepi@orangepi:~$ sudo cat /sys/class/power_supply/BAT0/status
Charging
```

