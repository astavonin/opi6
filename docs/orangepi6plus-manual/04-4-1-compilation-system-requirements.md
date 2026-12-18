# 4.1. Compilation System Requirements


### 4.1.1. Compile on Ubuntu22.04 computer using x64

1) Linux SDK orangepi-build supports running on computers with Ubuntu 22.04
，
installed. Therefore, before downloading orangepi-build , please ensure that the Ubuntu
version installed on the computer is Ubuntu 22.04. The command to check the installed
Ubuntu version on the computer is as follows. If the Release field does not display 22.04 ,
it means that the current Ubuntu version used does not meet the requirements. Please
replace the system before performing the following operations.

```console
test@test:~$ lsb_release -a
No LSB modules are available.
Distributor ID: Ubuntu
Description: Ubuntu 22.04.5 LTS
Release: 22.04
Codename: jammy
```


2) If the computer is installed with a Windows system and does not have Ubuntu 22.04
installed, you can consider using VirtualBox or VMware to install an Ubuntu 22.04
virtual machine on the Windows system.

3) The installation image download address for Ubuntu 22.04 amd64 version is:
https://mirrors.tuna.tsinghua.edu.cn/ubuntu-releases/22.04/ubuntu-22.04.5-desktop-amd64.iso
或者
https://repo.huaweicloud.com/ubuntu-releases/22.04/ubuntu-22.04.5-desktop-amd64.iso

4) After installing Ubuntu 22.04 on your computer or virtual machine, please first set the
software source of Ubuntu 22.04 to Qinghua Source, otherwise errors may occur during
software installation due to network issues.
a. The method of replacing Tsinghua Source can refer to the instructions on this
webpage.
https://mirrors.tuna.tsinghua.edu.cn/help/ubuntu/
b. Note that Ubuntu version needs to be switched to 22.04.


![p433](img/p433-2.jpg)


c. The contents of the /etc/apt/sources.list file that needs to be replaced are:

```console
test@test:~$ sudo mv /etc/apt/sources.list /etc/apt/sources.list.bak
test@test:~$ sudo vim /etc/apt/sources.list
#The source code mirror is commented out by default to improve the speed of apt update. You can uncomment it if
needed.
deb https://mirrors.tuna.tsinghua.edu.cn/ubuntu/ jammy main restricted universe multiverse
# deb-src https://mirrors.tuna.tsinghua.edu.cn/ubuntu/ jammy main restricted universe multiverse
deb https://mirrors.tuna.tsinghua.edu.cn/ubuntu/ jammy-updates main restricted universe multiverse
# deb-src https://mirrors.tuna.tsinghua.edu.cn/ubuntu/ jammy-updates main restricted universe multiverse
deb https://mirrors.tuna.tsinghua.edu.cn/ubuntu/ jammy-backports main restricted universe multiverse
# deb-src https://mirrors.tuna.tsinghua.edu.cn/ubuntu/ jammy-backports main restricted universe multiverse
deb https://mirrors.tuna.tsinghua.edu.cn/ubuntu/ jammy-security main restricted universe multiverse
# deb-src https://mirrors.tuna.tsinghua.edu.cn/ubuntu/ jammy-security main restricted universe multiverse
# Pre-release software repositories are not recommended for use.
# deb https://mirrors.tuna.tsinghua.edu.cn/ubuntu/ jammy-proposed main restricted universe multiverse
# deb-src https://mirrors.tuna.tsinghua.edu.cn/ubuntu/ jammy-proposed main restricted universe multiverse
```

d. After replacement, it is necessary to update the package information and ensure
that there are no errors.

```console
test@test:~$ sudo apt update
```

