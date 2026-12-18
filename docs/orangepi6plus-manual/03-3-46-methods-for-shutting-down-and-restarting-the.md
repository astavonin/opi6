# 3.46. Methods for shutting down and restarting the

development board

1) During the operation of the Linux system, if the Type-C power is directly unplugged
and the power is cut off, it may cause the file system to lose some data or be damaged.
Therefore, please use the poweroff command to shut down the Linux system of the
development board before unplugging the power.

```console
orangepi@orangepi:~$ sudo poweroff
```


2) In addition, the development board is equipped with a power button, which can be
briefly pressed to shut down the device. The position of the power button is as follows:


![p431](img/p431-2.jpg)


Note that when the power button is pressed on the Linux desktop system, a
confirmation box as shown in the figure below will pop up by default. You need to
click the Power Off option before shutting down, otherwise you will need to wait for
60 seconds before shutting down.


![p431](img/p431-3.jpg)


3) After shutting down, press the power button on the development board briefly to turn
it on. The location of the power button is as follows:


![p431](img/p431-4.jpg)


4) The command to restart the linux system is:

```console
orangepi@orangepi:~$ sudo reboot
```


5) In addition, there is a reset button on the development board that can be used to reset
the board. The reset button is located as follows:


![p432](img/p432-2.jpg)

