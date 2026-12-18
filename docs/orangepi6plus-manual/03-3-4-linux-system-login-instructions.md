# 3.4. Linux system login instructions


### 3.4.1. Linux system default login account and password

account password
root orangepi
orangepi orangepi

Note that when entering the password, the specific content of the input
password will not be displayed on the screen . After entering it, simply press enter.

### 3.4.2. Linux Desktop System Automatic Login Instructions

1) After the desktop version system starts, it will automatically log in to the desktop
without entering a password.


![p64](img/p064-2.jpg)

2) Running the following command can prevent the desktop version system from
automatically logging into the desktop.
a. Debian12 ：

```console
orangepi@orangepi:~$ sudo sed -i \
's/^AutomaticLoginEnable\s*=\s*true$/AutomaticLoginEnable = false/' \
/etc/gdm3/daemon.conf
```

b. Ubuntu24.04 ：

```console
orangepi@orangepi:~$ sudo sed -i \
's/^AutomaticLoginEnable\s*=\s*true$/AutomaticLoginEnable = false/' \
/etc/gdm3/custom.conf
```


3) Then restart the system and a login dialog box will appear. At this point, a password
is required to enter the system.

```console
orangepi@orangepi:~$ sudo reboot
```

