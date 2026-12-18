# 3.21. How to use RTC


1) There is an RTC battery interface reserved on the development board, the location is
shown below ：


![p169](img/p169-3.jpg)

2) The RTC battery you need to buy is as shown below. The interface is 2-pin, 1.0mm
pitch.


![p170](img/p170-2.jpg)


3) After connecting the RTC battery to the development board, use the following method
to test whether the RTC is working properly. ：
a. Boot into the system and use it to record the current time of the system;
b. Then use the poweroff command to shut down the system normally ；
c. Then unplug the power supply, make sure the development board is not
connected to the network cable and wireless network card, and wait a few
minutes. ；
d. Then restart the system. If you see the time advance by a few minutes after
entering the system, it means that the RTC module and battery are working
properly.

4) The command to view RTC information through the procfs interface of the Linux
system is ：

```console
orangepi@orangepi:~$ cat /proc/driver/rtc
rtc_time : 13:15:25
rtc_date : 2025-09-01
alrm_time : 00:00:00
alrm_date : 2021-10-16
alarm_IRQ : no
alrm_pending : no
update IRQ enabled : no
periodic IRQ enabled : no
periodic IRQ frequency : 1
max user IRQ frequency : 1
24hr : yes
```

