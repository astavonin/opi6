# 4.3. Compiling Linux Kernel


1) Run the build.sh script and remember to grant sudo privileges.

```console
test@test:~/orangepi-build$ sudo ./build.sh
```


If downloading code from github is slow, you can do it at Add the parameter
GITEE_SERVER=yes after ./build.sh, so that all repositories that need to be
downloaded during compilation will be downloaded from the gitee website.
The compilation command for adding the GITEE_SERVER=yes parameter is
as follows:

```console
test@test:~/orangepi-build$ sudo ./build.sh GITEE_SERVER=yes
```


2) Select the model of the development board and press Enter.


![p439](img/p439-2.jpg)


3) Select Kernel package and press enter.


![p439](img/p439-3.jpg)


4) Then it will prompt whether the kernel configuration interface needs to be displayed.
If the kernel configuration does not need to be modified, select the first one. If the kernel
configuration needs to be modified, select the second one.


![p440](img/p440-2.jpg)


5) Then select the kernel branch. ：
a. current branch will compile the Linux 6.1 kernel.
b. next branch will compile the Linux 6.6 kernel.


![p440](img/p440-3.jpg)


6) If step 4) selects the option to display the kernel configuration menu (second option),
a kernel configuration interface opened through make menuconfig will pop up. At this
time, you can directly modify the kernel configuration, save and exit after modification,
and the kernel source code will be compiled after exit.


![p440](img/p440-4.jpg)


a. If there is no need to modify the configuration options of the kernel, passing
KERNEL_CONFIGURE=no when running the build.sh script can temporarily
block the pop-up kernel configuration interface.

```console
test@test:~/orangepi-build$ sudo ./build.sh KERNEL_CONFIGURE=no
```

b. You can also set KERNEL_CONFIGURE=no in the
orangepi-build/userpatches/config-default.conf configuration file to permanently
disable this feature.
c. If the following error appears when compiling the kernel, it is due to the small
terminal interface of Ubuntu PC, which causes the make menuconfig interface to
not display. Please set the Ubuntu PC terminal to its maximum size and then run the
build.sh script again.


![p441](img/p441-2.jpg)


Please note that the following demonstration uses the Linux 6.1 kernel,
specifically the current branch. If you select the next branch, the displayed kernel
version and branch name will be slightly different. Also, the version number 1.0.2
may be updated. If you see a newer version number, that's normal.

7) The following is a partial explanation of the information prompted when compiling
kernel source code:
a. Version of linux kernel source code
[ o.k. ] Compiling current kernel [ 6.1.44 ]
b. The version of the cross compilation toolchain used
[ o.k. ] Compiler version [ aarch64-none-linux-gnu-gcc 12.3.1 ]
c. The default configuration file used by the kernel and the path where it is stored
[ o.k. ] Using kernel config file [ config/kernel/linux-cix-sky1-current.config ]
d. The path of the compiled kernel related deb package
[ o.k. ] Target directory [ orangepi-build/output/debs/ ]
e. The package name of the compiled kernel image deb package
[ o.k. ] File name [ linux-image-current-cix_1.0.2_arm64.deb ]
f. Compilation time used
[ o.k. ] Runtime [ 5 min ]
g. Finally, the compilation command for the kernel selected last time will be
displayed. The following command can be used to start compiling the kernel
source code without selecting it through the graphical interface
[ o.k. ] Repeat Build Options [ sudo ./build.sh BOARD=orangepi6plus
BRANCH=current BUILD_OPT=kernel KERNEL_CONFIGURE=yes ]

8) Check the kernel-related deb packages generated during compilation.
a. Linux6.1 ：
a) linux-headers-current-cix_1.0.2_arm64.deb Include kernel header files
b) linux-image-current-cix_1.0.2_arm64.deb Currently primarily used for updating
kernel modules

```console
test@test:~/orangepi-build$ ls output/debs/linux-*
output/debs/linux-image-current-cix_1.0.2_arm64.deb
output/debs/linux-headers-current-cix_1.0.2_arm64.deb
```

b. Linux6.6 ：
a) linux-headers-next-cix_1.0.2_arm64.deb Include kernel header files
b) linux-image-next-cix_1.0.2_arm64.deb Currently primarily used for updating kernel
modules

```console
test@test:~/orangepi-build$ ls output/debs/linux-*
output/debs/linux-image-next-cix_1.0.2_arm64.deb
output/debs/linux-headers-next-cix_1.0.2_arm64.deb
```

c. The paths to the compiled GPU, NPU, VPU, and ISP kernel driver .deb packages are shown
below. ：
a) Linux6.1 ：

```console
test@test:~/orangepi-build$ ls output/debs/cix_debs-current
cix-gpu-driver_1.0.0+2503.orangepi_arm64.deb
cix-npu-driver_1.0.0+2503.orangepi_arm64.deb
cix-isp-driver-v4l2_1.0.0+2503.orangepi_arm64.deb
cix-vpu-driver_1.0.0+2503.orangepi_arm64.deb
```

b) Linux6.6 ：

```console
test@test:~/orangepi-build$ ls output/debs/cix_debs-next
cix-gpu-driver_1.0.0+2503.orangepi_arm64.deb
cix-npu-driver_1.0.0+2503.orangepi_arm64.deb
cix-isp-driver-v4l2_1.0.0+2503.orangepi_arm64.deb
cix-vpu-driver_1.0.0+2503.orangepi_arm64.deb
```

d. The path to the compiled kernel image file is as follows:

```console
test@test:~/orangepi-build$ ls output/cix/Image
output/cix/Image
```

e. The path to the compiled dtb file is shown below. Note that the Linux 6.6 kernel currently
uses ACPI and does not use a device tree to configure the kernel.

```console
test@test:~/orangepi-build$ ls output/cix/sky1-orangepi*.dtb
output/cix/sky1-orangepi-6-plus.dtb
output/cix/sky1-orangepi-6-plus-40pin.dtb
output/cix/sky1-orangepi-6-plus-40pin-pwm.dtb
```


9) When the orangepi-bulid compilation system compiles the Linux kernel source code,
it first synchronizes the Linux kernel source code with the GitHub server's Linux kernel
source code. Therefore, if you want to modify the Linux kernel source code, you first
need to turn off the source code update function ( you need to compile the Linux kernel
source code completely before turning off this function, otherwise it will prompt that
the Linux kernel source code cannot be found. If it is a source code compressed
package downloaded from Baidu Cloud Drive, there is no problem because the
Linux source code is already cached ). Otherwise, the modifications made will be
restored. The method is as follows:
Set the IGNORE_UPDATES variable to "yes" in userpatches/config-default.conf

```console
test@test:~/orangepi-build$ vim userpatches/config-default.conf
IGNORE_UPDATES=" yes "
```


10) If modifications have been made to the kernel, the following method can be used to
update the kernel and kernel modules of the Linux system on the development board.
a. Upload the compiled Linux kernel module's .deb package, image file, and .dtb
file to the development board's Linux system.
a) Linux6.1 ：

```console
test@test:~/orangepi-build$ scp output/cix/Image root@192.168.1.xxx:/root/
test@test:~/orangepi-build$ scp output/cix/sky1-orangepi*.dtb \
root@192.168.1.xxx:/root/
test@test:~/orangepi-build$ scp \
output/debs/linux-image-current-cix_1.0.2_arm64.deb root@192.168.1.xxx:/root/
```

b) Linux6.6 ACPI ：

```console
test@test:~/orangepi-build$ scp output/cix/Image root@192.168.1.xxx:/root/
test@test:~/orangepi-build$ scp \
output/debs/linux-image-next-cix_1.0.2_arm64.deb root@192.168.1.xxx:/root/
```

b. Then log in to the development board and uninstall the installed Linux kernel
deb package.
a) Linux6.1 ：

```console
root@orangepi:~# apt purge -y linux-image-current-cix
```

b) Linux6.6 ：

```console
root@orangepi:~# apt purge -y linux-image-next-cix
```

c. Then install the new Linux kernel deb package that I just uploaded.
a) Linux6.1 ：

```console
root@orangepi:~# dpkg -i linux-image-current-cix_1.0.2_arm64.deb
```

b) Linux6.6 ：

```console
root@orangepi:~# dpkg -i linux-image-next-cix_1.0.2_arm64.deb
```

d. Then use the following command to update the kernel image.
If it is a TF card or USB drive startup, the nvme0n1p1 in the following
command needs to be replaced with the node name of the corresponding storage
device, such as sda1.

```console
root@orangepi:~# mount /dev/nvme0n1p1 /mnt
root@orangepi:~# mv Image /mnt/IMAGE
root@orangepi:~# umount /mnt
```

e. Then use the following command to update the dtb, which is only required for
Linux 6.1 kernel systems that use the device tree.
If it is a TF card or USB drive startup, the nvme0n1p1 in the following
command needs to be replaced with the node name of the corresponding storage
device, such as sda1.

```console
root@orangepi:~# mount /dev/nvme0n1p1 /mnt
root@orangepi:~# mv sky1-orangepi-6-plus.dtb \
/mnt/SKY1-ORANGEPI-6-PLUS.DTB
root@orangepi:~# mv sky1-orangepi-6-plus-40pin.dtb \
/mnt/SKY1-ORANGEPI-6-PLUS-40PIN.DTB
root@orangepi:~# mv sky1-orangepi-6-plus-40pin-pwm.dtb \
/mnt/SKY1-ORANGEPI-6-PLUS-40PIN-PWM.DTB
root@orangepi:~# umount /mnt
```

f. Then restart the development board and check if the kernel related modifications
have taken effect

```console
root@orangepi:~# reboot
```

