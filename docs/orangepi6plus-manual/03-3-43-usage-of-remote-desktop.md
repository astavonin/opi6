# 3.43. Usage of Remote Desktop


### 3.43.1. Usage of Debian12 Remote Desktop

Note that currently only the Linux 6.6 kernel's Debian12 system can use the
remote desktop described in this section normally during testing.

1) Open the settings.


![p261](img/p261-3.jpg)

2) Click on Sharing 。


![p262](img/p262-2.jpg)


3) Then it will prompt that a password needs to be set, and the password entered twice
must be the same.


![p262](img/p262-3.jpg)


4) Select Remote Desktop 。


![p262](img/p262-4.jpg)


If you cannot see the Remote Desktop option, please use the following command
to install it. After installation, please restart and continue testing.

```console
orangepi@orangepi:~$ sudo apt-get install -y gnome-remote-desktop
orangepi@orangepi:~$ sudo reboot
```


5) The setting method for Remote Desktop is as follows:
a. Check Remote Desktop to allow remote desktop connections.
b. Check Remote Control to allow remote control of the desktop. If not checked,
only the desktop can be viewed.
c. Set the username and password for remote connection in Authentication .


![p263](img/p263-2.jpg)


6) The connection method for Remote Desktop is as follows:
a. Open and run programs on a Windows computer that requires remote
connection using the Win+R key combination.


![p263](img/p263-3.jpg)


b. Enter mstsc in the running program to open a remote desktop connection .


![p264](img/p264-2.jpg)


c. Then enter the IP address of orangepi6plus.local or the development board in
computer (C) .


![p264](img/p264-3.jpg)


d. Then enter the username and password set in Authentication , and click OK .


![p264](img/p264-4.jpg)


e. Then choose yes.


![p265](img/p265-2.jpg)


f. Then you can see and control the desktop of the Linux system on the
development board.


![p265](img/p265-3.jpg)


### 3.43.2. Ubuntu24.04 Remote Desktop Usage

1) Open the settings.


![p266](img/p266-2.jpg)


2) Find and enter Remote Desktop 。


![p266](img/p266-3.jpg)


3) Then set a password, the password entered twice must be the same.


![p266](img/p266-4.jpg)

4) There are two options in Remote Desktop: Desktop Sharing and Remote Login .
Currently, only Desktop Sharing can be used normally in testing.


![p267](img/p267-2.jpg)


5) The usage method of Desktop Sharing is as follows:
a. Check Desktop Sharing to share the currently logged in desktop.
b. Check Remote Control to allow remote control of the desktop. If not checked,
only the desktop can be viewed.
c. Set the username and password for remote connection in Login Details .


![p267](img/p267-3.jpg)


d. Then open and run the program on the Windows computer that requires remote
connection using the Win+R key combination.


![p268](img/p268-2.jpg)


e. Enter mstsc in the running program to open a remote desktop connection .


![p268](img/p268-3.jpg)


f. 然 后 Then enter the IP address: port number of the development board, and
click Connect . Please note that the port number may not be 3389. Please
refer to the actual number you see .


![p268](img/p268-4.jpg)


g. Then enter the username and password set in Login Details , and click OK .


![p269](img/p269-2.jpg)


h. Then choose yes


![p269](img/p269-3.jpg)


i. Then you can see and control the desktop of the Linux system on the
development board.


![p270](img/p270-2.jpg)

