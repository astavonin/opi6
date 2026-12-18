# 3.7. How to use the M.2 E-Key PCIe Wi-Fi 6+ Bluetooth

module

1) First, you need to purchase a PCIe Wi-Fi6+Bluetooth module. The table below shows
the modules that have been adapted.
serial model physical image Supported OS
number
1 AX210 Debian


![p86](img/p086-2.jpg)

（ PCIe+USB
interface)

2 RTL8852BE Debian


![p86](img/p086-3.jpg)

（ PCIe+USB
interface)

Note: For RTL8852BE, please do not purchase the module shown in the figure
below. It has been tested and used to cause problems.


![p86](img/p086-4.jpg)


2) Then insert the module into the M.2 E-Key interface of the development board and
secure it in the position shown in the figure below:


![p87](img/p087-2.jpg)


3) Then use the lspci command. If you can see the Wi-Fi module information, it means
the module is in good contact.
a. The AX210 display is as follows:

```console
orangepi@orangepi:~$ lspci | grep "Network"
0002:21:00.0 Network controller: Intel Corporation Wi-Fi 6 AX210/AX211/AX411
160MHz (rev 1a)
```

b. The RTL8852 display is as follows:

```console
orangepi@orangepi:~$ lspci | grep "Network"
0003:01:00.0 Network controller: Realtek Semiconductor Co., Ltd. RTL8852BE PCIe
802.11ax Wireless Network Controller
```


4) Then use the following command to see that there will be an additional Wi-Fi device
node.
The device node name for Wi Fi may not always be wlan0, please refer to what
you actually see.

```console
orangepi@orangepi:~$ sudo ifconfig
......
wlan0 : flags=4099<UP,BROADCAST,MULTICAST> mtu 1500
ether 64:49:7d:7b:18:9e txqueuelen 1000 (Ethernet)
RX packets 0 bytes 0 (0.0 B)
RX errors 0 dropped 0 overruns 0 frame 0
TX packets 0 bytes 0 (0.0 B)
TX errors 0 dropped 0 overruns 0 carrier 0 collisions 0
```


5) For Wi-Fi connection and testing methods, please refer to the Wi-Fi connection test
section and will not be repeated here.
6) Use the following command to see a Bluetooth device.

```console
orangepi@orangepi:~$ hciconfig
hci0: Type: Primary Bus: USB
BD Address: 64:49:7D:7B:18:A2 ACL MTU: 1021:4 SCO MTU: 96:6
UP RUNNING PSCAN
RX bytes:18252 acl:0 sco:0 events:2890 errors:0
TX bytes:710514 acl:0 sco:0 commands:2888 errors:0
```


7) For the Bluetooth testing method, please refer to the Bluetooth Usage section , which
will not be repeated here.
