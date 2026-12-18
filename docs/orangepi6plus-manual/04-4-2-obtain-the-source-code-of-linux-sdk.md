# 4.2. Obtain the source code of linux sdk


### 4.2.1. Download orangepi-build


1) The linux sdk actually refers to the orangepi-build code, which is modified based on
the armbian build compilation system. Using orangepi-build, multiple versions of linux
images can be compiled. First, download the code for orangepi-build. The command is as
follows:
a. The command downloaded from github is as follows:

```console
test@test:~$ sudo apt-get update && sudo apt-get install -y git
test@test:~$ git clone https://github.com/orangepi-xunlong/orangepi-build.git -b next
```

b. The command downloaded from gitee is as follows:

```console
test@test:~$ sudo apt-get update && sudo apt-get install -y git
test@test:~$ git clone https://gitee.com/orangepi-xunlong/orangepi-build.git -b next
```


Note that the Orange Pi 6 Plus development board requires downloading the
next branch source code of orangepi-build. The git clone command above needs to
specify the branch of orangepi-build source code as next.


![p435](img/p435-2.jpg)



![p435](img/p435-3.jpg)


Downloading the code for orangepi-build through the git clone command does
not require entering the username and password of a github or gitee account. If you
are prompted to enter the username and password of a github or gitee account after
entering the git clone command, it is usually because the address of the
orangepi-build repository after git clone is entered incorrectly. Please carefully
check the spelling of the command for errors.

2) The current linux kernel version used by the development board is as follows:
branch Linux kernel version
current Linux6.1
next Linux6.6
The branch mentioned here and the branch of orangepi-build source code are
not the same thing, please don't confuse them. This branch is mainly used to
distinguish between different versions of kernel source code.
At present, the linux6.1 bsp kernel provided by this chip is defined as the
current branch.
At present, we define the Linux 6.6 BSP kernel provided by this chip as the next
branch.

3) After downloading orangepi-build, it will include the following files and folders
a. build.sh : Compile startup script
b. external : Contains configuration files required for compiling images, specific
scripts, and source code for some programs, etc
c. LICENSE : GPL 2 License File
d. README.md : orangepi-build documentation
e. scripts : General script for compiling linux images

```console
test@test:~/orangepi-build$ ls
build.sh external LICENSE README.md scripts
```


If you download the code for orangepi-build from github you may find that the
orangepi-build does not contain the source code for the linux kernel, nor does it
require a cross compilation toolchain to compile the linux kernel. This is normal
because these things are stored in other separate repositories or on certain servers
(the address will be detailed below). orangepi-build specifies the download addresses
for the linux kernel and cross compilation toolchain in the script and configuration
files. When running orangepi-build, if it finds that these things are not available
locally, it will automatically go to the corresponding location to download them.

### 4.2.2. Download the cross compilation toolchain

1) When orangepi-build runs for the first time, it automatically downloads the cross
compilation toolchains and places it in the toolchains folder. After running the build.sh
script of orangepi-build, it checks whether all the cross compilation toolchains in
toolchains exist. If they do not exist, it will restart the download. If they do exist, it will
be used directly without repeated downloads.


![p437](img/p437-2.jpg)


2) The cross compilation toolchain used to compile linux kernel source code is:

```console
test@test:~/orangepi-build$ ls toolchains/
arm-gnu-toolchain-12.3.rel1-x86_64-aarch64-none-linux-gnu
```


If there is a problem with downloading the cross compilation toolchain, you can
download toolchains.tar.gz from the official tool and extract it to the top-level
directory of orangepi-build.


![p437](img/p437-3.jpg)


The decompression command for toolchains.tar.gz is as follows:

```console
test@test:~/orangepi-build$ tar zxf toolchains.tar.gz
test@test:~/orangepi-build$ ls toolchains
arm-gnu-toolchain-12.3.rel1-x86_64-aarch64-none-linux-gnu
```


### 4.2.3. Explanation of the complete directory structure of

orangepi-build
1) After downloading the orangepi-build repository, it does not include the linux kernel
or cross compilation toolchain. The source code of the linux kernel is stored in a separate
git repository:
a. The git repository where the Linux6.1 kernel source code is stored is as follows:
a) Github ：
https://github.com/orangepi-xunlong/linux-orangepi/tree/orange-pi-6.1-cix
b) Gitee ：
https://gitee.com/orangepi-xunlong/orange-pi-6.1-cix
b. The git repository where the Linux6.6 kernel source code is stored is as follows:
a) Github ：
https://github.com/orangepi-xunlong/linux-orangepi/tree/orange-pi-6.6-cix
b) Gitee ：
https://gitee.com/orangepi-xunlong/orange-pi-6.6-cix
2) When orangepi-build is first run, it will download the cross compilation toolchain and
linux kernel source code. After successfully compiling the linux image once, the files and
folders that can be seen in orangepi-build are:
a. build.sh : Compile startup script
b. external : Contains configuration files required for compiling the image, scripts
for specific functions, and source code for some programs. The rootfs
compressed file cached during the image compilation process is also stored in
the external file
c. kernel : This folder contains the Linux kernel source code. The folder named
orange-pi-6.1-cix contains the kernel source code for the `current` branch of this
chip series development board, and the folder named orange-pi-6.6-cix `contains
the kernel source code for the `next` branch. Please do not manually change the
names of these kernel source code folders. If you do, the compilation system will
download the kernel source code again during runtime.
d. LICENSE : GPL 2 License File
e. README.md : orangepi-build documentation
f. output : Files containing compiled Linux (e.g., .deb packages), compilation logs,
and compiled images.
g. scripts : General script for compiling linux images
h. toolchains : Store cross compilation toolchain
i. userpatches : Store the configuration files required for compiling scripts

```console
test@test:~/orangepi-build$ ls
build.sh external kernel LICENSE output README.md scripts
toolchains userpatches
```

