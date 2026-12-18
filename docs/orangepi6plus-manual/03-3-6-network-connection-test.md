# 3.6. Network connection test


### 3.6.1. 5G Ethernet Port Test

1) The development board has two 5G Ethernet ports. The testing method for both ports
is the same. First, plug one end of the network cable into the Ethernet port of the
development board and the other end into the router. Make sure the network is open.

2) After the system starts, the IP address will be automatically assigned to the Ethernet
card through DHCP , and no other configuration is required.

3) The command to check the IP address in the Linux system of the development board
is as follows:
Please note that the names of network interfaces on different Linux systems may
vary and may not always be eth0 and eth1. Please refer to what you actually see.

```console
orangepi@orangepi:~$ sudo ifconfig eth0
eth0: flags=4163<UP,BROADCAST,RUNNING,MULTICAST> mtu 1500
inet 10.31.3.166 netmask 255.255.0.0 broadcast 10.31.255.255
inet6 fe80::2297:b465:28ea:65a8 prefixlen 64 scopeid 0x20<link>
ether 00:00:4c:68:22:19 txqueuelen 1000 (Ethernet)
RX packets 17482 bytes 10125819 (9.6 MiB)
RX errors 0 dropped 2 overruns 0 frame 0
TX packets 7506 bytes 736594 (719.3 KiB)
TX errors 0 dropped 0 overruns 0 carrier 0 collisions 0
device interrupt 108
orangepi@orangepi:~$ sudo ifconfig eth1
eth1: flags=4163<UP,BROADCAST,RUNNING,MULTICAST> mtu 1500
inet 10.31.3.168 netmask 255.255.0.0 broadcast 10.31.255.255
inet6 fe80::4d2a:20bf:e016:95a6 prefixlen 64 scopeid 0x20<link>
inet6 fe80::869e:b9c8:686f:dc3d prefixlen 64 scopeid 0x20<link>
ether 00:00:4c:68:22:1a txqueuelen 1000 (Ethernet)
RX packets 6637 bytes 615215 (600.7 KiB)
RX errors 0 dropped 1 overruns 0 frame 0
TX packets 95 bytes 15025 (14.6 KiB)
TX errors 0 dropped 0 overruns 0 carrier 0 collisions 0
device interrupt 110
```


When using ifconfig to check the IP address, if the following message is
displayed, it is because sudo is not added. The correct command is: sudo ifconfig

```console
orangepi@orangepi:~$ ifconfig
Command 'ifconfig' is available in the following places
* /sbin/ifconfig
* /usr/sbin/ifconfig
```

The command could not be located because '/sbin:/usr/sbin' is not included in the PATH
environment variable.
This is most likely caused by the lack of administrative privileges associated with your
user account.
ifconfig: command not found

There are three ways to check the IP address after the development board is
started:
1. Connect the monitor, then log in to the system and use the ifconfig command to
view the IP address
2. Enter the ifconfig command in the UART2 debug serial port terminal to view the
IP address
3. If you don't have a debug serial port or an HDMI display, you can also check the
IP address of the development board's network port through the router's
management interface. If you can't see the IP address using this method, the
debugging method is as follows:
A ） First check whether the Linux system has started normally. If the green
light on the development board is flashing, it usually has started normally. If only
the blue light is on, it means the system has not started normally.
B ） Check whether the network cable is plugged in tightly, or try another cable;
C ） Try another router (I've encountered many router issues, such as the router
not being able to assign an IP address properly, or the IP address being assigned
properly but not visible in the router)
D ） If there is no router to replace, you can only connect a monitor or use the
debug serial port to view the IP address

It should also be noted that the development board DHCP automatically assigns
an IP address and does not require any settings on the development board.

4) The command to test network connectivity is as follows. The ping command can be
interrupted by pressing the Ctrl+C shortcut key.
Please note that the names of network interfaces on different Linux systems may
vary and may not always be eth0 and eth1. Please refer to what you actually see.

```console
orangepi@orangepi:~$ ping www.baidu.com -I eth0 #Test command for one of the network
ports
orangepi@orangepi:~$ ping www.baidu.com -I eth1 #Test command for another network port
PING www.a.shifen.com (183.2.172.177) from 10.31.3.166 eth0: 56(84) bytes of data.
64 bytes from 183.2.172.177 (183.2.172.177): icmp_seq=1 ttl=54 time=18.6 ms
64 bytes from 183.2.172.177 (183.2.172.177): icmp_seq=2 ttl=54 time=18.6 ms
^C
--- www.a.shifen.com ping statistics ---
5 packets transmitted, 5 received, 0% packet loss, time 4006ms
rtt min/avg/max/mdev = 15.030/17.607/18.988/1.501 ms
```


### 3.6.2. Wi-Fi connection test

First of all, please note that there is no Wi-Fi module on the development board.
An external PCIe network card or USB network card is required to use the Wi-Fi
function.
For instructions on using the external PCIe network card, please refer to the
section " How to use the M.2 E-Key PCIe Wi-Fi6+ Bluetooth module . "
For instructions on using the external USB network card, please refer to the
USB wireless network card testing section.
3.6.2.1. How to connect to Wi-Fi via nmcli command

If the development board is not connected to an Ethernet or monitor, but only to
a serial port, it's recommended to use the commands demonstrated in this section to
connect to a Wi-Fi network. This is because nmtui can only display characters and
not a graphical interface in some serial port software (such as minicom). However, if
the development board is connected to an Ethernet or monitor, you can still use the
commands demonstrated in this section to connect to a Wi-Fi network.

The commands shown below all assume the Wi-Fi network device node name is
wlan0. However, different Wi-Fi modules may have different node names. Please
replace them with the actual node name you see.

1) Log in to the Linux system first. There are three ways:
a. If the development board is connected to a network cable, you can log in to t he
Linux system remotely via SSH .
b. If the development board is connected to the debug serial port, you can log in to
the Linux system using a serial terminal.
c. If the development board is connected to a monitor, you can log in to the Linux
system using the desktop displayed on the monitor.

2) Then use the nmcli dev Wi-Fi command to scan the surrounding Wi-Fi hotspots.

```console
orangepi@orangepi:~$ nmcli dev wifi
```



![p69](img/p069-2.jpg)


3) Then use the nmcli command to connect to the scanned Wi-Fi hotspot, where ：
a. Wi-Fi_name needs to be replaced with the name of the Wi-Fi hotspot you want
to connect to ；
b. Wi-Fi_passw needs to be replaced with the password of the Wi-Fi hotspot you
want to connect to.

```console
orangepi@orangepi:~$ sudo nmcli dev wifi connect Wi-Fi_name password
Wi-Fi_passwd
Device 'wlan0' successfully activated with 'cf937f88-ca1e-4411-bb50-61f402eef293'.
```


4) Use the ip addr show wlan0 command to view the Wi-Fi IP address.
The device node name of Wi-Fi is not always wlan0. Please refer to the actual
one you see.

```console
orangepi@orangepi:~$ sudo ifconfig wlan0
wlan0: flags=4163<UP,BROADCAST,RUNNING,MULTICAST> mtu 1500
inet 10.31.1.91 netmask 255.255.0.0 broadcast 10.31.255.255
inet6 fe80::ea57:7f73:3c12:bb54 prefixlen 64 scopeid 0x20<link>
inet6 fe80::6786:c0ae:6658:f25c prefixlen 64 scopeid 0x20<link>
ether e0:75:26:4c:ab:dd txqueuelen 1000 (Ethernet)
RX packets 1428 bytes 188043 (183.6 KiB)
RX errors 0 dropped 5 overruns 0 frame 0
TX packets 114 bytes 24063 (23.4 KiB)
TX errors 0 dropped 0 overruns 0 carrier 0 collisions 0
```


5) Use the ping command to test the connectivity of the Wi-Fi network. The ping
command can be interrupted by pressing the Ctrl+C shortcut key.
The device node name of Wi-Fi is not always wlan0. Please refer to the actual
one you see.

```console
orangepi@orangepi:~$ ping www.orangepi.org -I wlan0
PING www.orangepi.org (182.92.236.130) from 192.168.1.49 wlan0: 56(84) bytes of
data.
64 bytes from 182.92.236.130 (182.92.236.130): icmp_seq=1 ttl=52 time=43.5 ms
64 bytes from 182.92.236.130 (182.92.236.130): icmp_seq=2 ttl=52 time=41.3 ms
64 bytes from 182.92.236.130 (182.92.236.130): icmp_seq=3 ttl=52 time=44.9 ms
64 bytes from 182.92.236.130 (182.92.236.130): icmp_seq=4 ttl=52 time=45.6 ms
64 bytes from 182.92.236.130 (182.92.236.130): icmp_seq=5 ttl=52 time=48.8 ms
^C
--- www.orangepi.org ping statistics ---
5 packets transmitted, 5 received, 0% packet loss, time 4006ms
rtt min/avg/max/mdev = 41.321/44.864/48.834/2.484 ms
```


3.6.2.2. How to connect to Wi-Fi via nmtui command

1) Log in to the Linux system first. There are three ways:
a. If the development board is connected to a network cable, you can log in to the
Linux system remotely via SSH .
b. If the development board is connected to the debug serial port, you can log in to
the Linux system using a serial terminal (use MobaXterm as the serial port
software; minicom will not display the graphical interface).
c. If the development board is connected to a monitor, you can log in to the Linux
system using the desktop displayed on the monitor.

2) Then enter the nmtui command in the command line to open the Wi-Fi connection
interface.

```console
orangepi@orangepi:~$ sudo nmtui
```


3) Enter the nmtui command to open the interface as shown below:


![p71](img/p071-2.jpg)


4) Select Activate a connect and press Enter.


![p72](img/p072-2.jpg)


5) Then you can see all the searched Wi-Fi hotspots.


![p72](img/p072-3.jpg)


6) Select the Wi-Fi hotspot you want to connect to, then use the Tab key to position the
cursor on Activate and press Enter.


![p72](img/p072-4.jpg)

7) Then a dialog box for entering a password will pop up. Enter the corresponding
password in the Password field and press Enter to start connecting to Wi-Fi.


![p73](img/p073-2.jpg)


8) After the Wi-Fi connection is successful, a "*" will be displayed in front of the
connected Wi-Fi name.


![p73](img/p073-3.jpg)


9) Use the ip addr show wlan0 command to view the Wi-Fi IP address.
The device node name of Wi-Fi is not always wlan0. Please refer to the actual
one you see.

```console
orangepi@orangepi:~$ sudo ifconfig wlan0
wlan0: flags=4163<UP,BROADCAST,RUNNING,MULTICAST> mtu 1500
inet 10.31.1.91 netmask 255.255.0.0 broadcast 10.31.255.255
inet6 fe80::ea57:7f73:3c12:bb54 prefixlen 64 scopeid 0x20<link>
inet6 fe80::6786:c0ae:6658:f25c prefixlen 64 scopeid 0x20<link>
ether e0:75:26:4c:ab:dd txqueuelen 1000 (Ethernet)
RX packets 1428 bytes 188043 (183.6 KiB)
RX errors 0 dropped 5 overruns 0 frame 0
TX packets 114 bytes 24063 (23.4 KiB)
TX errors 0 dropped 0 overruns 0 carrier 0 collisions 0
```


10) Use the ping command to test the connectivity of the Wi-Fi network. The ping
command can be interrupted by pressing the Ctrl+C shortcut key.
The device node name of Wi-Fi is not always wlan0. Please refer to the actual
one you see.

```console
orangepi@orangepi:~$ ping www.orangepi.org -I wlan0
PING www.orangepi.org (182.92.236.130) from 192.168.1.49 wlan0: 56(84) bytes of
data.
64 bytes from 182.92.236.130 (182.92.236.130): icmp_seq=1 ttl=52 time=43.5 ms
64 bytes from 182.92.236.130 (182.92.236.130): icmp_seq=2 ttl=52 time=41.3 ms
64 bytes from 182.92.236.130 (182.92.236.130): icmp_seq=3 ttl=52 time=44.9 ms
64 bytes from 182.92.236.130 (182.92.236.130): icmp_seq=4 ttl=52 time=45.6 ms
64 bytes from 182.92.236.130 (182.92.236.130): icmp_seq=5 ttl=52 time=48.8 ms
^C
--- www.orangepi.org ping statistics ---
5 packets transmitted, 5 received, 0% packet loss, time 4006ms
rtt min/avg/max/mdev = 41.321/44.864/48.834/2.484 ms
```


3.6.2.3. How to connect to Wi-Fi on the desktop

1) Click Settings (you don ’ t need to connect an Ethernet cable when testing Wi-Fi).


![p75](img/p075-2.jpg)


2) Click Settings (you don ’ t need to connect an Ethernet cable when testing Wi-Fi).


![p75](img/p075-3.jpg)


3) Then select the Wi-Fi hotspot you want to connect to.


![p76](img/p076-2.jpg)


4) Then enter the password for the Wi-Fi hotspot.


![p76](img/p076-3.jpg)


5) Then click Connect to start the connection.


![p76](img/p076-4.jpg)


6) The display after Wi-Fi connection is completed is as follows:


![p77](img/p077-2.jpg)


7) After connecting to Wi-Fi, you can open the browser to check whether you can access
the Internet. The browser entrance is shown in the figure below:


![p77](img/p077-3.jpg)


8) If you can access other web pages after opening the browser, it means the Wi-Fi
connection is normal.


![p77](img/p077-4.jpg)


### 3.6.3. How to set a static IP address


3.6.3.1. Using nmtui to set a static IP address

1) First run the nmtui command.

```console
orangepi@orangepi:~$ sudo nmtui
```


2) Then select Edit a connection and press Enter.


![p78](img/p078-2.jpg)


3) Then select the network interface for which you want to set a static IP address. For
example, to set a static IP address for an Ethernet interface, select Wired connection 1
or Wired connection 2 .


![p78](img/p078-3.jpg)


4) Then select Edit using the Tab key and press Enter.


![p79](img/p079-2.jpg)


5) Then use the Tab key to move the cursor to the <Automatic> position shown in the
figure below to configure IPv4.


![p79](img/p079-3.jpg)


6) Press Enter, use the up and down arrow keys to select Manual , and then press Enter to
confirm.


![p79](img/p079-4.jpg)


7) The display after selection is as shown below:


![p79](img/p079-5.jpg)

8) Then use the Tab key to move the cursor to <Show> .


![p80](img/p080-2.jpg)


9) Press Enter, and the following setting interface will pop up.


![p80](img/p080-3.jpg)


10) Then you can set the IP address (Addresses), gateway (Gateway) and DNS server
address as shown in the figure below (there are many other settings options, please
explore them yourself). Please set them according to your specific needs. The values set
in the figure below are just an example .


![p81](img/p081-2.jpg)


11) After setting, move the cursor to <OK> in the lower right corner and press Enter to
confirm.


![p81](img/p081-3.jpg)


12) Then click <Back> to return to the previous selection interface.


![p81](img/p081-4.jpg)


13) Then select Activate a connection , move the cursor to <OK> , and finally press
Enter


![p82](img/p082-2.jpg)


14) Then select the network interface you want to configure, such as Wired connection
2 , move the cursor to <Deactivate> , and press Enter to disable Wired connection 2 .


![p82](img/p082-3.jpg)


15) Then reselect and enable Wired connection 2 so that the static IP set previously will
take effect.


![p82](img/p082-4.jpg)


16) Then you can exit nmtui by pressing the <Back> and Quit buttons.


![p83](img/p083-3.jpg)



![p83](img/p083-2.jpg)


17) You can see through the following command that the IP address of the network port
has become the static IP address set previously.
Please note that the names of network interfaces on different Linux systems may
vary and may not always be eth0 and eth1. Please refer to what you actually see.

```console
orangepi@orangepi:~$ sudo ifconfig eth1
eth1: flags=4163<UP,BROADCAST,RUNNING,MULTICAST> mtu 1500
inet 192.168.1.100 netmask 255.255.255.0 broadcast 192.168.1.255
inet6 fe80::1fb1:5c53:9479:5239 prefixlen 64 scopeid 0x20<link>
ether 00:00:4c:68:22:1a txqueuelen 1000 (Ethernet)
RX packets 21289 bytes 5393604 (5.1 MiB)
RX errors 0 dropped 5 overruns 0 frame 0
TX packets 320 bytes 37621 (36.7 KiB)
TX errors 0 dropped 0 overruns 0 carrier 0 collisions 0
device interrupt 110
```


18) Then use a network cable to connect the development board's static IP address to
another device's network port. Ensure that the other device's IP address is in the same
network segment as the development board's static IP address.

19) Then test the network connectivity to check whether the IP address can be used
normally. The ping command can be interrupted by pressing Ctrl+C .
Please note that the names of network interfaces on different Linux systems may
vary and may not always be eth0 and eth1. Please refer to what you actually see.

```console
orangepi@orangepi:~$ ping 192.168.1.47 -I eth1
PING 192.168.1.47 (192.168.1.47) from 192.168.1.100 eth1: 56(84) bytes of data.
64 bytes from 192.168.1.47: icmp_seq=1 ttl=64 time=0.233 ms
64 bytes from 192.168.1.47: icmp_seq=2 ttl=64 time=0.263 ms
^C
--- 192.168.1.47 ping statistics ---
5 packets transmitted, 5 received, 0% packet loss, time 4042ms
rtt min/avg/max/mdev = 0.233/0.262/0.275/0.015 ms
```


3.6.3.2. Using nmcli to set a static IP address

1) To set a static IP address for the network port, first plug the network cable into the
development board. To set a static IP address for Wi-Fi, first connect to Wi-Fi and
then set the static IP address.

2) Then use the nmcli con show command to view the names of the network devices. As
shown below, Wired connection 1 and Wired connection 2 are the names of the
Ethernet interfaces.

```console
orangepi@orangepi:~$ nmcli con show
NAME UUID TYPE DEVICE
Wired connection 1 c043c817-1156-3b72-a559-9a8cd642bf70 ethernet enP3p49s0
Wired connection 2 6f74598a-ccc6-358b-be05-87eaf34df930 ethernet enP4p65s0
```


3) Then enter the following command, where:
a. "Wired connection 2" indicates setting a static IP address for the Ethernet port.
If you need to set a static IP address for another network port, change it to the
name of the corresponding network interface (which can be obtained using the
nmcli con show command);
b. ipv4.addresses The following field indicates the static IP address to be set. You
can modify it to your desired value ；
c. ipv4.gateway indicates the gateway address.

```console
orangepi@orangepi:~$ sudo nmcli con mod "Wired connection 2" \
ipv4.addresses "192.168.1.110" \
ipv4.gateway "192.168.1.1" \
ipv4.dns "8.8.8.8" \
ipv4.method "manual"
```


4) Then restart the Linux system.

```console
orangepi@orangepi:~$ sudo reboot
```


5) Through the following command, you can see that the IP address of the network port
has become the static IP address set previously.
Please note that the names of network interfaces on different Linux systems may
vary and may not always be eth0 and eth1. Please refer to what you actually see.

```console
orangepi@orangepi:~$ sudo ifconfig eth1
eth1: flags=4163<UP,BROADCAST,RUNNING,MULTICAST> mtu 1500
inet 192.168.1.100 netmask 255.255.255.0 broadcast 192.168.1.255
inet6 fe80::1fb1:5c53:9479:5239 prefixlen 64 scopeid 0x20<link>
ether 00:00:4c:68:22:1a txqueuelen 1000 (Ethernet)
RX packets 21289 bytes 5393604 (5.1 MiB)
RX errors 0 dropped 5 overruns 0 frame 0
TX packets 320 bytes 37621 (36.7 KiB)
TX errors 0 dropped 0 overruns 0 carrier 0 collisions 0
device interrupt 110
```


6) Then use a network cable to connect the development board's static IP address to
another device's network port. Make sure the other device's IP address is in the same
network segment as the development board's static IP address.

7) Then test the network connectivity to check whether the IP address can be used
normally. The ping command can be interrupted by pressing Ctrl+C .
Please note that the names of network interfaces on different Linux systems may
vary and may not always be eth0 and eth1. Please refer to what you actually see.

```console
orangepi@orangepi:~$ ping 192.168.1.47 -I eth1
PING 192.168.1.47 (192.168.1.47) from 192.168.1.100 eth1: 56(84) bytes of data.
64 bytes from 192.168.1.47: icmp_seq=1 ttl=64 time=0.233 ms
64 bytes from 192.168.1.47: icmp_seq=2 ttl=64 time=0.263 ms
^C
--- 192.168.1.47 ping statistics ---
5 packets transmitted, 5 received, 0% packet loss, time 4042ms
rtt min/avg/max/mdev = 0.233/0.262/0.275/0.015 ms
```

