# 3.12. USB interface test


### 3.12.1. 9-pin pin header to expand two USB2.0 ports

1) The USB interfaces directly available on the development board are as follows:


![p107](img/p107-3.jpg)


2) In addition, there is a 9-pin pin header on the development board that can be used to
expand two USB2.0 Host interfaces. Its location is as follows:


![p107](img/p107-4.jpg)


3) To expand the USB port via a 9-pin header, you need to prepare a cable as shown in
the figure below.


![p107](img/p107-5.jpg)


4) The expansion cable connector shown in the figure below needs to be plugged into the
9-pin header on the development board. Note that there is a solid pin that corresponds to
the pin without a header on the development board.


![p108](img/p108-2.jpg)



![p108](img/p108-3.jpg)


5) The other end of the extension cable can then be used to connect two USB 2.0
devices.


![p108](img/p108-4.jpg)


### 3.12.2. Test method for connecting a USB mouse or keyboard

1) Plug the USB keyboard into the USB port of the development board.

2) Connect the development board to the monitor.

3) If the mouse or keyboard can operate the system normally, it means that the USB
interface is working properly (the mouse can only be used in the desktop version of the
system).

### 3.12.3. Test method for connecting USB storage devices

1) First, insert the USB flash drive or USB mobile hard drive into the USB port of the
development board.

2) Execute the following command. If you can see the output of sdX, it means that the
USB drive has been successfully recognized.

```console
orangepi@orangepi:~$ cat /proc/partitions | grep "sd*"
major minor #blocks name
8 0 30044160 sda
8 1 30043119 sda1
```


3) If the USB drive does not mount automatically, you can use the mount command to
mount the USB drive to /mnt, and then you can view the files in the USB drive.

```console
orangepi@orangepi:~$ sudo mount /dev/sda1 /mnt/
orangepi@orangepi:~$ ls /mnt/
test.txt
```


4) After mounting, you can use the df -h command to view the capacity usage and mount
point of the USB drive.

```console
orangepi@orangepi:~$ df -h | grep "sd"
/dev/sda1 29G 208K 29G 1% /mnt
```


### 3.12.4. USB Camera Test Method

1) First, you need to prepare a USB camera that supports the UVC protocol, as shown in
the figure below or a similar one, and then insert the USB camera into the USB port of
the development board.


![p109](img/p109-2.jpg)


2) Use the v4l2-ctl command to see that the device node information of the USB camera
is /dev/video2 .

```console
orangepi@orangepi:~$ v4l2-ctl --list-devices | grep -A 1 -i "usb"
Q8 HD Webcam: Q8 HD Webcam ( usb -xhci-hcd.3.auto-1):
/dev/video2
```


Note that the l in v4l2 is a lowercase letter l, not the number 1.
In addition, the serial number of the video may not always be video2. Please
refer to the actual video you see.

3) You can use Cheese to directly open the USB camera on the desktop system. The
Cheese opening method is shown in the figure below:


![p110](img/p110-2.jpg)


The interface after Cheese opens the USB camera is as shown below:


![p110](img/p110-3.jpg)


If the camera is not displaying, please select the USB camera in the Device as
follows:
1. Open Preferences 。


![p110](img/p110-4.jpg)


2. Then click on the dropdown menu of Device.


![p111](img/p111-2.jpg)


3. Then select the Device device node corresponding to the USB camera.


![p111](img/p111-3.jpg)


4. Then Cheese can see the preview screen of the USB camera.

4) Use fswebcam to test the USB camera.
a. Install fswebcam

```console
orangepi@orangepi:~$ sudo apt update
orangepi@orangepi:~$ sudo apt-get install -y fswebcam
```

b. After installing fswebcam, you can use the following command to take pictures
a) The -d option is used to specify the device node of the USB camera
b) --no-banner is used to remove the watermark of the photo
c) -r option is used to specify the resolution of the photo
d) -S option is used to set the number of frames to skip ahead
e) ./image.jpg is used to set the name and path of the generated photo
Please note that the sequence number of the video may not always be video2,
please refer to what you actually see.

```console
orangepi@orangepi:~$ sudo fswebcam -d /dev/video2 \
--no-banner -r 1280x720 -S 5 ./image.jpg
```

c. After taking the photos, you can use the scp command to transfer the captured
images to an Ubuntu PC for viewing. Please modify the IP address and path
according to the actual situation.

```console
orangepi@orangepi:~$ scp image.jpg test@192.168.1.xx:/home/test
```

d. On the desktop of the development board, you can directly view the captured
images through the monitor.

### 3.12.5. Type-C USB0 Device Test Method

1) The development board has two Type-C interfaces. Only the Type-C1 interface
supports the Device function, while the Type-C2 interface does not. The location of the
Type-C1 interface is as follows:


![p112](img/p112-2.jpg)


2) Use a USB 2.0 or USB 3.0 cable to connect the Type-C1 port to a Windows computer.


![p112](img/p112-3.jpg)


3) When the Type-C1 port is connected to a computer via a data cable, it will
automatically switch to device mode.
a. Linux6.1 ：

```console
orangepi@orangepi:~$ cat /sys/class/usb_role/9010000.usb-controller-role-switch/role
device
```

b. Linux6.6 ACPI ：

```console
orangepi@orangepi:~$ cat /sys/class/usb_role/CIXH2031:00-role-switch/role
device
```

4) Use the following command on the development board to virtualize the Type-C port
into a network port.
a. Linux6.1 ：

```console
orangepi@orangepi:~$ sudo usb_gadget_setup.sh
Setting up USB NCM Gadget...
```

Create gadget directory...
Setting the device descriptor...
Set string descriptor...
Create configuration...
Creating NCM Functions...
Linking functionality to configuration...
Enable USB device controller...
Enabled UDC: 9010000.usb-controller
USB NCM Gadget Configuration complete!
The device should now be recognized as a USB network device.
b. Linux6.6 ：

```console
orangepi@orangepi:~$ sudo usb_gadget_setup.sh
Setting up USB NCM Gadget...
```

Create gadget directory...
Set device descriptor...
Set string descriptor...
Create configuration...
Creating NCM Capabilities...
Linking functionality to configuration...
Enable USB device controller...
Enabled UDC: CIXH2031:00
USB NCM Gadget Configuration complete!
The device should now be recognized as a USB network device.

5) After the settings are completed, you can see an additional USB0 network port in the
Linux system of the development board.

```console
orangepi@orangepi:~$ sudo ifconfig usb0
usb0: flags=4163<UP,BROADCAST,RUNNING,MULTICAST> mtu 1500
inet 169.254.84.56 netmask 255.255.0.0 broadcast 169.254.255.255
inet6 fe80::13b4:624b:e730:ca0a prefixlen 64 scopeid 0x20<link>
ether 2e:09:41:b9:58:ed txqueuelen 1000 (Ethernet)
RX packets 23 bytes 3566 (3.4 KiB)
RX errors 0 dropped 0 overruns 0 frame 0
TX packets 30 bytes 5896 (5.7 KiB)
TX errors 0 dropped 0 overruns 0 carrier 0 collisions 0
```


6) Use the following command to set a static IP address for the USB0 network port of the
development board.

```console
orangepi@orangepi:~$ sudo ip link set usb0 down
orangepi@orangepi:~$ sudo ip addr flush dev usb0
orangepi@orangepi:~$ sudo ip addr add 192.168.10.1/24 dev usb0
orangepi@orangepi:~$ sudo ip link set usb0 up
```


7) If everything is normal, a virtual USB network port will appear on your Windows
computer. If you don't see the USB network port, try unplugging and plugging the data
cable. The network port name shown below will change, so please refer to the actual
port name.


![p114](img/p114-2.jpg)


8) Then set a static IP address for the USB network port on your Windows computer.
Make sure the set IP address is in the same network segment as the IP address of the
USB0 network port on the development board.


![p115](img/p115-2.jpg)


9) Then test that both directions can be pinged successfully.
a. Windows computer pings the development board


![p115](img/p115-3.jpg)


b. The development board pings the Windows computer.

```console
orangepi@orangepi:~$ ping 192.168.10.2 -I usb0
```



![p115](img/p115-4.jpg)


### 3.12.6. USB Wireless Network Card Test

The currently tested USB wireless network cards are shown below. Please test other
models of USB wireless network cards yourself. If they do not work, you need to
transplant the corresponding USB wireless network card driver
Serial model Actual picture
number
1 RTL8723BU


![p116](img/p116-2.jpg)

Support 2.4G WIFI+BT4.0

2 RTL8811


![p116](img/p116-3.jpg)

support 2.4G +5G WIFI

3.12.6.1. RTL8723BU Testing

1) First, insert the RTL8723BU wireless network card module into the USB port of the
development board.

2) The Linux system will then automatically load the RTL8723BU Bluetooth and WIFI
related kernel modules. You can see through the lsmod command that the following
kernel modules have been automatically loaded.

```console
orangepi@orangepi:~$ lsmod | grep rtl
rtl8xxxu 122880 0
```


3) You can see the loading information of the RTL8723BU module through the dmesg
command

```console
orangepi@orangepi:~$ dmesg
......
[ 51.228574] [2025:09:26 07:45:24][pid:162,cpu10,kworker/10:1]usb 5-1: new high-speed USB device
number 2 using xhci-hcd
[ 51.382897] [pid:471,cpu0,kworker/u25:1]Bluetooth: hci0: RTL: examining hci_ver=06 hci_rev=000b
lmp_ver=06 lmp_subver=8723
[ 51.383883] [pid:471,cpu0,kworker/u25:1]Bluetooth: hci0: RTL: rom_version status=0 version=1
[ 51.383894] [pid:471,cpu0,kworker/u25:1]Bluetooth: hci0: RTL: loading rtl_bt/rtl8723b_fw.bin
[ 51.430131] [pid:471,cpu0,kworker/u25:1]Bluetooth: hci0: RTL: loading rtl_bt/rtl8723b_config.bin
[ 51.430380] [pid:471,cpu0,kworker/u25:1]Bluetooth: hci0: RTL: cfg_sz 68, total sz 22564
[ 51.451118] [pid:4031,cpu10,(udev-worker)]usb 5-1: This Realtek USB WiFi dongle (0x0bda:0xb720)
is untested!
[ 51.451130] [pid:4031,cpu10,(udev-worker)]usb 5-1: Please report results to Jes.Sorensen@gmail.com
[ 51.520812] [pid:4031,cpu11,(udev-worker)]usb 5-1: Vendor: Realtek
[ 51.520826] [pid:4031,cpu11,(udev-worker)]usb 5-1: Product: 802.11n WLAN Adapter
[ 51.520832] [pid:4031,cpu11,(udev-worker)]usb 5-1: rtl8723bu_parse_efuse: dumping efuse (0x200
bytes):
[ 51.520838] [pid:4031,cpu11,(udev-worker)]usb 5-1: 00: 29 81 03 7c 01 08 21 00
......
[ 51.521045] [pid:4031,cpu11,(udev-worker)]usb 5-1: 1f8: ff ff ff ff ff ff ff ff
[ 51.521049] [pid:4031,cpu11,(udev-worker)]usb 5-1: RTL8723BU rev E (SMIC) 1T1R, TX queues 3,
WiFi=1, BT=1, GPS=0, HI PA=0
[ 51.521056] [pid:4031,cpu11,(udev-worker)]usb 5-1: RTL8723BU MAC: 00:13:ef:f4:58:ae
[ 51.521061] [pid:4031,cpu11,(udev-worker)]usb 5-1: rtl8xxxu: Loading firmware
rtlwifi/rtl8723bu_nic.bin
[ 51.521726] [pid:4031,cpu11,(udev-worker)]usb 5-1: Firmware revision 35.0 (signature 0x5301)
[ 51.865584] [pid:471,cpu0,kworker/u25:1]Bluetooth: hci0: RTL: fw version 0x0e2f9f73
[ 51.981137] [pid:2173,cpu11,bluetoothd]Bluetooth: MGMT ver 1.22
[ 51.992129] [pid:4045,cpu0,modprobe]NET: Registered PF_ALG protocol family
[ 52.413788] [2025:09:26 07:45:25][pid:4031,cpu11,(udev-worker)]usbcore: registered new interface
driver rtl8xxxu
[ 52.413807] [pid:4031,cpu11,(udev-worker)]do_boottime_initcall, initcall
rtl8xxxu_module_init+0x0/0x1000 [rtl8xxxu] returned 0 after 962778 usecs
```


4) Then use the sudo ifconfig command to see that an additional network device is
added. For the WiFi connection and test methods, please refer to the WiFi connection
test section, which will not be repeated here.

```console
orangepi@orangepi:~$ sudo ifconfig
......
wlan0: flags=4099<UP,BROADCAST,MULTICAST> mtu 1500
ether 00:13:ef:f4:58:ae txqueuelen 1000 (Ethernet)
RX packets 0 bytes 0 (0.0 B)
RX errors 0 dropped 0 overruns 0 frame 0
TX packets 0 bytes 0 (0.0 B)
TX errors 0 dropped 0 overruns 0 carrier 0 collisions 0
```

5) Then use the hciconfig command to see the USB Bluetooth device.

```console
orangepi@orangepi:~$ sudo apt update && sudo apt install bluez
orangepi@orangepi:~$ hciconfig
hci0: Type: Primary Bus: USB
BD Address: 00:13:EF:F4:58:AE ACL MTU: 820:8 SCO MTU: 255:16
DOWN
RX bytes:1252 acl:0 sco:0 events:125 errors:0
TX bytes:23307 acl:0 sco:0 commands:125 errors:0
```


6) For the Bluetooth testing method, please refer to the instructions in the Bluetooth
Usage section , which will not be repeated here.

3.12.6.2. RTL8811 Test

1) First, insert the RTL8811 wireless network card module into the USB port of the
development board.

2) Then the Linux system will automatically load the kernel modules related to RTL8811
WIFI. You can see through the lsmod command that the following kernel modules have
been automatically loaded.

```console
orangepi@orangepi:~$ lsmod
Module Size Used by
8821cu 1839104 0
```


3) Use the dmesg command to view the loading information of the RTL8811 module.

```console
orangepi@orangepi:~$ dmesg
[ 34.201228] [2025:09:26 07:53:32][pid:142,cpu10,kworker/10:1]usb 5-1: new high-speed USB device number 2
using xhci-hcd
[ 34.376278] [pid:3812,cpu0,(udev-worker)]Driver 'rtl8821cu' needs updating - please use bus_type methods
[ 34.553675] [pid:3812,cpu0,(udev-worker)]usbcore: registered new interface driver rtl8821cu
[ 34.553690] [pid:3812,cpu0,(udev-worker)]do_boottime_initcall, initcall rtw_drv_entry+0x0/0x1000 [8821cu]
returned 0 after 177427 usecs
[ 35.416855] [2025:09:26 07:53:33][pid:73,cpu11,kworker/11:1]IPv6: ADDRCONF(NETDEV_CHANGE): wlan0:
link becomes ready
```

4) Then use the sudo ifconfig command to see that an additional network device is
added. For the WiFi connection and test methods, please refer to the WiFi connection
test section, which will not be repeated here.

```console
orangepi@orangepi:~$ sudo ifconfig
......
wlan0: flags=4099<UP,BROADCAST,MULTICAST> mtu 1500
ether 00:13:ef:f4:58:ae txqueuelen 1000 (Ethernet)
RX packets 0 bytes 0 (0.0 B)
RX errors 0 dropped 0 overruns 0 frame 0
TX packets 0 bytes 0 (0.0 B)
TX errors 0 dropped 0 overruns 0 carrier 0 collisions 0
```


### 3.12.7. How to use the TF card slot

The TF card slot is transferred through the USB interface, so when the TF card is
inserted into the TF card slot, the TF card is equivalent to a USB storage device.

The location of the TF card slot is as follows ：


![p119](img/p119-2.jpg)


When a TF card is inserted into the TF card slot, if it is recognized normally, you can
use the fdisk -l command to see a storage device named sdx, such as sda.

```console
orangepi@orangepi:~$ sudo fdisk -l
......
Disk /dev/sda: 29.73 GiB , 31927042048 bytes, 62357504 sectors
Disk model: MassStorageClass
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: gpt
Disk identifier: 437A156C-902D-4A19-ABB9-0A41287A51C7
```


Device Start End Sectors Size Type
/dev/sda1 2048 62355455 62353408 29.7G Linux filesystem

The TF card slot of the development board supports hot plugging. For example, if
you insert a TF card after the system starts, it can be recognized normally.

3.13. Audio Test

### 3.13.1. Test Method for Audio Playback via Type-C Interface

1) The development board has two Type-C interfaces, both of which support audio
playback. The one closest to the board is Type-C interface 1, and the one closest to the
network port is Type-C interface 2.


![p120](img/p120-2.jpg)


2) Before testing audio, please use a Type-C to HDMI cable to connect the development
board to an HDMI monitor with audio, and make sure the HDMI monitor displays the
desktop normally.


![p120](img/p120-3.jpg)


3) You can use the aplay -l command to see all the audio devices currently supported by
the Linux system, as shown below:
a. Linux6.1 ：

```console
orangepi@orangepi:~$ sudo aplay -l
**** List of PLAYBACK Hardware Devices ****
card 0: cixsky1 [cix,sky1], device 0: hda hda-audio-codec-0 []
Subdevices: 1/1
Subdevice #0: subdevice #0
card 0: cixsky1 [cix,sky1], device 1: dptx0_audio i2s-hifi-1 [dptx0_audio i2s-hifi-1]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 0: cixsky1 [cix,sky1], device 2: dptx1_audio i2s-hifi-2 [dptx1_audio i2s-hifi-2]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 0: cixsky1 [cix,sky1], device 3: dptx3_audio i2s-hifi-3 [dptx3_audio i2s-hifi-3]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 0: cixsky1 [cix,sky1], device 4: dptx4_audio i2s-hifi-4 [dptx4_audio i2s-hifi-4]
Subdevices: 1/1
Subdevice #0: subdevice #0
```

b. Linux6.6 ACPI ：

```console
orangepi@orangepi:~$ sudo aplay -l
**** List of PLAYBACK Hardware Devices ****
card 0: HDA [CIX SKY1 ORAPI 6P HDA], device 0: ALC269VC Analog [ALC269VC
Analog]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 1: cixsky1 [cix,sky1], device 0: soc:i2s5-dp0 i2s-hifi-0 [soc:i2s5-dp0 i2s-hifi-0]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 1: cixsky1 [cix,sky1], device 1: soc:i2s6-dp1 i2s-hifi-1 [soc:i2s6-dp1 i2s-hifi-1]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 1: cixsky1 [cix,sky1], device 2: soc:i2s8-dp3 i2s-hifi-2 [soc:i2s8-dp3 i2s-hifi-2]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 1: cixsky1 [cix,sky1], device 3: soc:i2s9-dp4 i2s-hifi-3 [soc:i2s9-dp4 i2s-hifi-3]
Subdevices: 1/1
Subdevice #0: subdevice #0
```


4) The Type-C1 interface in Linux6.1 corresponds to the dptx0_audio device, and the
Type-C1 interface in Linux6.6 corresponds to the i2s5-dp0 audio device. The command
to play audio is shown below. If the monitor can hear the sound, it indicates that the test
is normal.
a. Linux6.1 ：

```console
orangepi@orangepi:~$ sudo aplay -D hw:0,1 /usr/share/sounds/alsa/audio.wav
```

b. Linux6.6 ACPI ：

```console
orangepi@orangepi:~$ sudo aplay -D hw:1,0 /usr/share/sounds/alsa/audio.wav
```


5) The Type-C2 interface in Linux6.1 corresponds to the dptx1_audio audio device, and
the Type-C1 interface in Linux6.6 corresponds to the i2s6-dp1 audio device. The
command to play audio is shown below. If the monitor can hear the sound, it indicates
that the test is normal.
a. Linux6.1 ：

```console
orangepi@orangepi:~$ sudo aplay -D hw:0,2 /usr/share/sounds/alsa/audio.wav
```

b. Linux6.6 ：

```console
orangepi@orangepi:~$ sudo aplay -D hw:1,1 /usr/share/sounds/alsa/audio.wav
```


### 3.13.2. Test method for DP interface audio playback

1) The development board has a DP interface, the location of which is shown in the
figure below:


![p122](img/p122-2.jpg)


2) Then use a DP to HDMI cable to connect the development board and the HDMI
monitor, and make sure the HDMI monitor displays the desktop normally.


![p122](img/p122-3.jpg)


3) You can use the aplay -l command to see all the audio devices currently supported by
the Linux system, as shown below ：
a. Linux6.1 ：

```console
orangepi@orangepi:~$ sudo aplay -l
**** List of PLAYBACK Hardware Devices ****
card 0: cixsky1 [cix,sky1], device 0: hda hda-audio-codec-0 []
Subdevices: 1/1
Subdevice #0: subdevice #0
card 0: cixsky1 [cix,sky1], device 1: dptx0_audio i2s-hifi-1 [dptx0_audio i2s-hifi-1]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 0: cixsky1 [cix,sky1], device 2: dptx1_audio i2s-hifi-2 [dptx1_audio i2s-hifi-2]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 0: cixsky1 [cix,sky1], device 3: dptx3_audio i2s-hifi-3 [dptx3_audio i2s-hifi-3]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 0: cixsky1 [cix,sky1], device 4: dptx4_audio i2s-hifi-4 [dptx4_audio i2s-hifi-4]
Subdevices: 1/1
Subdevice #0: subdevice #0
```

b. Linux6.6 ACPI ：

```console
orangepi@orangepi:~$ sudo aplay -l
**** List of PLAYBACK Hardware Devices ****
card 0: HDA [CIX SKY1 ORAPI 6P HDA], device 0: ALC269VC Analog [ALC269VC
Analog]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 1: cixsky1 [cix,sky1], device 0: soc:i2s5-dp0 i2s-hifi-0 [soc:i2s5-dp0 i2s-hifi-0]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 1: cixsky1 [cix,sky1], device 1: soc:i2s6-dp1 i2s-hifi-1 [soc:i2s6-dp1 i2s-hifi-1]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 1: cixsky1 [cix,sky1], device 2: soc:i2s8-dp3 i2s-hifi-2 [soc:i2s8-dp3 i2s-hifi-2]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 1: cixsky1 [cix,sky1], device 3: soc:i2s9-dp4 i2s-hifi-3 [soc:i2s9-dp4 i2s-hifi-3]
Subdevices: 1/1
Subdevice #0: subdevice #0
```

4) In Linux 6.1, the DP interface corresponds to the dptx3_audio audio device, and in
Linux 6.6, the DP interface corresponds to the i2s8-dp3 audio device. The command to
play audio is shown below. If the monitor can hear the sound, the test is normal.
a. Linux6.1 ：

```console
orangepi@orangepi:~$ sudo aplay -D hw:0,3 /usr/share/sounds/alsa/audio.wav
Playing WAVE 'audio.wav' : Signed 16 bit Little Endian, Rate 44100 Hz, Stereo
```

b. Linux6.6 ACPI ：

```console
orangepi@orangepi:~$ sudo aplay -D hw:1,2 /usr/share/sounds/alsa/audio.wav
Playing WAVE 'audio.wav' : Signed 16 bit Little Endian, Rate 44100 Hz, Stereo
```


### 3.13.3. HDIM Interface Audio Playback Testing Methods

1) The development board has an HDMI port, located as shown in the image below. ：


![p124](img/p124-2.jpg)


2) Connect the development board and the HDMI monitor using an HDMI to HDMI
cable, and ensure that the HDMI monitor displays the desktop normally.


![p124](img/p124-3.jpg)


3) The aplay -l ` command can be used to view all the audio devices currently supported
by the Linux system, as shown below ：
a. Linux6.1 ：

```console
orangepi@orangepi:~$ sudo aplay -l
**** List of PLAYBACK Hardware Devices ****
card 0: cixsky1 [cix,sky1], device 0: hda hda-audio-codec-0 []
Subdevices: 1/1
Subdevice #0: subdevice #0
card 0: cixsky1 [cix,sky1], device 1: dptx0_audio i2s-hifi-1 [dptx0_audio i2s-hifi-1]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 0: cixsky1 [cix,sky1], device 2: dptx1_audio i2s-hifi-2 [dptx1_audio i2s-hifi-2]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 0: cixsky1 [cix,sky1], device 3: dptx3_audio i2s-hifi-3 [dptx3_audio i2s-hifi-3]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 0: cixsky1 [cix,sky1], device 4: dptx4_audio i2s-hifi-4 [dptx4_audio i2s-hifi-4]
Subdevices: 1/1
Subdevice #0: subdevice #0
```

b. Linux6.6 ACPI ：

```console
orangepi@orangepi:~$ sudo aplay -l
**** List of PLAYBACK Hardware Devices ****
card 0: HDA [CIX SKY1 ORAPI 6P HDA], device 0: ALC269VC Analog [ALC269VC
Analog]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 1: cixsky1 [cix,sky1], device 0: soc:i2s5-dp0 i2s-hifi-0 [soc:i2s5-dp0 i2s-hifi-0]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 1: cixsky1 [cix,sky1], device 1: soc:i2s6-dp1 i2s-hifi-1 [soc:i2s6-dp1 i2s-hifi-1]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 1: cixsky1 [cix,sky1], device 2: soc:i2s8-dp3 i2s-hifi-2 [soc:i2s8-dp3 i2s-hifi-2]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 1: cixsky1 [cix,sky1], device 3: soc:i2s9-dp4 i2s-hifi-3 [soc:i2s9-dp4 i2s-hifi-3]
Subdevices: 1/1
Subdevice #0: subdevice #0
```


4) In Linux 6.1, the HDMI interface corresponds to the dptx4_audio audio device, and in
Linux 6.6, the HDMI interface corresponds to the i2s9-dp4 audio device. The command
to play audio is shown below. If the monitor can hear sound, the test is normal.
a. Linux6.1 ：

```console
orangepi@orangepi:~$ sudo aplay -D hw:0,4 /usr/share/sounds/alsa/audio.wav
Playing WAVE 'audio.wav' : Signed 16 bit Little Endian, Rate 44100 Hz, Stereo
```

b. Linux6.6 ACPI ：

```console
orangepi@orangepi:~$ sudo aplay -D hw:1,3 /usr/share/sounds/alsa/audio.wav
Playing WAVE 'audio.wav' : Signed 16 bit Little Endian, Rate 44100 Hz, Stereo
```


### 3.13.4. Test Method for Audio Playback via Headphone Interface

a. Linux6.1 ：

```console
orangepi@orangepi:~$ sudo aplay -l
**** List of PLAYBACK Hardware Devices ****
card 0: cixsky1 [cix,sky1], device 0: hda hda-audio-codec-0 []
Subdevices: 1/1
Subdevice #0: subdevice #0
card 0: cixsky1 [cix,sky1], device 1: dptx0_audio i2s-hifi-1 [dptx0_audio i2s-hifi-1]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 0: cixsky1 [cix,sky1], device 2: dptx1_audio i2s-hifi-2 [dptx1_audio i2s-hifi-2]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 0: cixsky1 [cix,sky1], device 3: dptx3_audio i2s-hifi-3 [dptx3_audio i2s-hifi-3]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 0: cixsky1 [cix,sky1], device 4: dptx4_audio i2s-hifi-4 [dptx4_audio i2s-hifi-4]
Subdevices: 1/1
Subdevice #0: subdevice #0
```

b. Linux6.6 ACPI ：

```console
orangepi@orangepi:~$ sudo aplay -l
**** List of PLAYBACK Hardware Devices ****
card 0: HDA [CIX SKY1 ORAPI 6P HDA], device 0: ALC269VC Analog [ALC269VC Analog]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 1: cixsky1 [cix,sky1], device 0: soc:i2s5-dp0 i2s-hifi-0 [soc:i2s5-dp0 i2s-hifi-0]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 1: cixsky1 [cix,sky1], device 1: soc:i2s6-dp1 i2s-hifi-1 [soc:i2s6-dp1 i2s-hifi-1]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 1: cixsky1 [cix,sky1], device 2: soc:i2s8-dp3 i2s-hifi-2 [soc:i2s8-dp3 i2s-hifi-2]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 1: cixsky1 [cix,sky1], device 3: soc:i2s9-dp4 i2s-hifi-3 [soc:i2s9-dp4 i2s-hifi-3]
Subdevices: 1/1
Subdevice #0: subdevice #0
```


2) The following settings need to be configured before testing headphone audio
playback.
a. Linux6.1 ：

```console
orangepi@orangepi:~$ sudo amixer cset iface=MIXER,name='ClassD AMP Mute' 1
orangepi@orangepi:~$ sudo amixer cset iface=MIXER,name='HP Out Mute' 0
orangepi@orangepi:~$ sudo amixer cset iface=MIXER,name='Headset Switch' 1
```

b. Linux6.6 ACPI ：

```console
orangepi@orangepi:~$ sudo amixer -c 0 cset iface=MIXER,name='Auto-Mute Mode' 0
orangepi@orangepi:~$ sudo amixer -c 0 cset iface=MIXER,name='Master Playback Switch' on
orangepi@orangepi:~$ sudo amixer -c 0 cset iface=MIXER,name='Master Playback Volume' 100
orangepi@orangepi:~$ sudo amixer -c 0 cset iface=MIXER,name='Headphone Playback Switch' on,on
orangepi@orangepi:~$ sudo amixer -c 0 cset iface=MIXER,name='Headphone Playback Volume' 100,100
orangepi@orangepi:~$ sudo amixer -c 0 cset iface=MIXER,name='Speaker Playback Switch' off,off
```


3) The command to set the volume is shown below. The volume parameter range is
from 0 to 100. The following command will set the volume to 50%.
a. Linux6.1 ：

```console
orangepi@orangepi:~$ sudo amixer set Master 50
```

b. Linux6.6 ACPI ：

```console
orangepi@orangepi:~$ sudo amixer -c 0 cset iface=MIXER,name='Master Playback Volume' 50
```


4) The command to play audio through the headphone jack is shown below. If you can
hear sound through the headphones, the test is normal.

```console
orangepi@orangepi:~$ sudo aplay -D hw:0,0 /usr/share/sounds/alsa/audio.wav
```


### 3.13.5. Test method for audio playback of speaker interface

1) Prepare two speakers similar to the ones shown below. The speaker socket on the
development board has a 2-pin 1.0mm pitch.


![p128](img/p128-2.jpg)


2) The locations of the two speaker ports on the development board are shown below.
Once the speakers are prepared, plug them into the speaker ports on the development
board.


![p128](img/p128-3.jpg)


3) Use the aplay -l command to see all the audio devices currently supported by the
Linux system, as shown below:
a. Linux6.1 ：

```console
orangepi@orangepi:~$ sudo aplay -l
**** List of PLAYBACK Hardware Devices ****
card 0: cixsky1 [cix,sky1], device 0: hda hda-audio-codec-0 []
Subdevices: 1/1
Subdevice #0: subdevice #0
card 0: cixsky1 [cix,sky1], device 1: dptx0_audio i2s-hifi-1 [dptx0_audio i2s-hifi-1]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 0: cixsky1 [cix,sky1], device 2: dptx1_audio i2s-hifi-2 [dptx1_audio i2s-hifi-2]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 0: cixsky1 [cix,sky1], device 3: dptx3_audio i2s-hifi-3 [dptx3_audio i2s-hifi-3]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 0: cixsky1 [cix,sky1], device 4: dptx4_audio i2s-hifi-4 [dptx4_audio i2s-hifi-4]
Subdevices: 1/1
Subdevice #0: subdevice #0
```

b. Linux6.6 ACPI ：

```console
orangepi@orangepi:~$ sudo aplay -l
**** List of PLAYBACK Hardware Devices ****
card 0: HDA [CIX SKY1 ORAPI 6P HDA], device 0: ALC269VC Analog
[ALC269VC Analog]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 1: cixsky1 [cix,sky1], device 0: soc:i2s5-dp0 i2s-hifi-0 [soc:i2s5-dp0 i2s-hifi-0]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 1: cixsky1 [cix,sky1], device 1: soc:i2s6-dp1 i2s-hifi-1 [soc:i2s6-dp1 i2s-hifi-1]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 1: cixsky1 [cix,sky1], device 2: soc:i2s8-dp3 i2s-hifi-2 [soc:i2s8-dp3 i2s-hifi-2]
Subdevices: 1/1
Subdevice #0: subdevice #0
card 1: cixsky1 [cix,sky1], device 3: soc:i2s9-dp4 i2s-hifi-3 [soc:i2s9-dp4 i2s-hifi-3]
Subdevices: 1/1
Subdevice #0: subdevice #0
```


4) The following settings need to be performed before testing the speaker audio
playback.
a. Linux6.1 ：

```console
orangepi@orangepi:~$ sudo amixer cset iface=MIXER,name='ClassD AMP Mute' 0
orangepi@orangepi:~$ sudo amixer cset iface=MIXER,name='HP Out Mute' 1
```

b. Linux6.6 ACPI ：

```console
orangepi@orangepi:~$ sudo amixer -c 0 cset iface=MIXER,name='Auto-Mute Mode' 0
orangepi@orangepi:~$ sudo amixer -c 0 cset iface=MIXER,name='Master Playback Switch' on
orangepi@orangepi:~$ sudo amixer -c 0 cset iface=MIXER,name='Master Playback Volume' 100
orangepi@orangepi:~$ sudo amixer -c 0 cset iface=MIXER,name='Speaker Playback Switch' on,on
orangepi@orangepi:~$ sudo amixer -c 0 cset iface=MIXER,name='Speaker Playback Volume' 100,100
orangepi@orangepi:~$ sudo amixer -c 0 cset iface=MIXER,name='Headphone Playback Switch' off,off
```


5) The command to set the volume is as follows. The volume parameter value range is 0
to 100. The following command will set the volume to 100%.
a. Linux6.1 ：

```console
orangepi@orangepi:~$ sudo amixer set Master 100
```

b. Linux6.6 ACPI ：

```console
orangepi@orangepi:~$ sudo amixer -c 0 cset iface=MIXER,name='Master Playback Volume' 100
```


6) The command to play audio through the speaker interface is as follows. If the speaker
can hear the sound, the test is normal.

```console
orangepi@orangepi:~$ sudo aplay -D hw:0,0 /usr/share/sounds/alsa/audio.wav
```


### 3.13.6. Test Method for Audio Recording via Headphone Interface

1) Plug the headphones with recording function into the headphone jack of the
development board.


![p130](img/p130-2.jpg)


2) Then set the audio channel for headphone recording.
a. Linux6.1 ：

```console
orangepi@orangepi:~$ sudo amixer cset iface=MIXER,name='Headphone Mic Switch' 1
orangepi@orangepi:~$ sudo amixer set 'HP Mic' 2
```

b. Linux6.6 ACPI ：

```console
orangepi@orangepi:~$ sudo amixer -c 0 cset iface=MIXER,name='Capture Switch' on,on
orangepi@orangepi:~$ sudo amixer -c 0 cset iface=MIXER,name='Capture Volume' 39,39
orangepi@orangepi:~$ sudo amixer -c 0 cset iface=MIXER,name='Mic Boost Volume' 3,3
orangepi@orangepi:~$ sudo amixer -c 0 cset iface=MIXER,name='Internal Mic Boost Volume' 0,0
```


3) The command for recording with headphones is as follows:

```console
orangepi@orangepi:~$ sudo arecord -Dhw:0,0 -c 2 -r 48000 -d 5 -f S16_LE arecord.wav
Playing WAVE 'audio.wav' : Signed 16 bit Little Endian, Rate 44100 Hz, Stereo
```


4) After the recording is completed, a recording file named arecord.wav will be
generated in the current directory.

```console
orangepi@orangepi:~$ ls arecord.wav
arecord.wav
```


5) Then you can play the recorded arecord.wav audio to headphones or HDMI display.
If you can hear the sound, it means the test is successful.

### 3.13.7. Test Method for MIC Interface Audio Recording

1) Prepare a MIC similar to the one shown below. The MIC socket on the development
board has a 2-pin 1.0mm pitch.


![p131](img/p131-2.jpg)


2) The location of the MIC interface on the development board is shown below. After
preparing the MIC, please insert it into the MIC interface on the development board.


![p131](img/p131-3.jpg)


3) Then set the audio channel for MIC recording.
a. Linux6.1 ：

```console
orangepi@orangepi:~$ sudo amixer cset iface=MIXER,name='Mic2 Switch' 1
orangepi@orangepi:~$ sudo amixer set Mic2 3
```

b. Linux6.6 ACPI ：

```console
orangepi@orangepi:~$ sudo amixer -c 0 cset iface=MIXER,name='Capture Switch' on,on
orangepi@orangepi:~$ sudo amixer -c 0 cset iface=MIXER,name='Capture Volume' 39,39
orangepi@orangepi:~$ sudo amixer -c 0 cset iface=MIXER,name='Internal Mic Boost Volume' 3,3
orangepi@orangepi:~$ sudo amixer -c 0 cset iface=MIXER,name='Mic Boost Volume' 0,0
```


4) The MIC recording command is as follows ：

```console
orangepi@orangepi:~$ sudo arecord -Dhw:0,0 -c 2 -r 48000 -d 5 -f S16_LE arecord.wav
Playing WAVE 'audio.wav' : Signed 16 bit Little Endian, Rate 44100 Hz, Stereo
```

5) After the recording is completed, a recording file named arecord.wav will be
generated in the current directory.

```console
orangepi@orangepi:~$ ls arecord.wav
arecord.wav
```


6) Then you can play the recorded arecord.wav audio to headphones or HDMI display. If
you can hear the sound, it means the test is successful.
