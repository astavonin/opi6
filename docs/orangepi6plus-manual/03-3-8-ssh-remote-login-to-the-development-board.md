# 3.8. SSH remote login to the development board


By default, Linux systems have SSH remote login enabled and allow the root
user to log in. Before logging in via SSH, ensure that you are connected to an
Ethernet or Wi-Fi network. Then, use the sudo ifconfig command or check your
router to obtain the IP address of the development board.

### 3.8.1. SSH remote login to the development board under Ubuntu

1) Get the IP address of the development board.

2) Then you can remotely log in to the Linux system through the ssh command.

```console
test@test:~$ ssh root@10.31.3.166 #Need to be replaced with the IP address
of the development board
root@10.31.3.166's password: #Enter the password here. The default
password is orangepi
```


Please note that when entering the password, the specific content of the
password will not be displayed on the screen . Just press Enter after entering it.

3) After successfully logging into the system, the display is as shown below


![p89](img/p089-2.jpg)


If SSH fails to log in to the Linux system, first check whether the IP address of
the development board can be pinged. If the ping is successful, log in to the Linux
system through the serial port or the monitor and then enter the following command
on the development board to try to connect again:

```console
orangepi@orangepi:~$ sudo rm /etc/ssh/ssh_host_*
orangepi@orangepi:~$ sudo dpkg-reconfigure openssh-server
```


### 3.8.2. SSH remote login to the development board under Windows

1) First, obtain the IP address of the development board.

2) Under Windows, you can use MobaXterm to remotely log in to the development
board. First, create a new ssh session.
a. Open Session .
b. Select SSH in Session Settings.
c. Enter the development board's IP address in Remote host .
d. Enter your Linux username, such as root or orangepi , in Specify username .
e. Click OK .


![p90](img/p090-2.jpg)


3) You will be prompted to enter a password. The default password for both root and
orangepi users is orangepi.
Please note that when entering the password, the specific content of the
password will not be displayed on the screen . Just press Enter after entering it.


![p90](img/p090-3.jpg)


4) After successfully logging into the system, the display is as shown below:


![p91](img/p091-2.jpg)

