# 4.5. Compiling Linux Images


1) Run the build.sh script, remember to grant sudo privileges

```console
test@test:~/orangepi-build$ sudo ./build.sh
```

If the code download from GitHub is slow, you can add the parameter
"GITEE_SERVER=yes" after "./build.sh". In this way, all the repositories that
need to be downloaded during the compilation will be downloaded from the Gitee
website.
The compilation command for adding the GITEE_SERVER=yes parameter is
as follows:

```console
test@test:~/orangepi-build$ sudo ./build.sh GITEE_SERVER=yes
```


2) Then select the model of the development board


![p449](img/p449-2.jpg)


3) Select Full OS image for flashing and press Enter


![p449](img/p449-3.jpg)


4) Then you will be prompted whether you want to display the kernel configuration
interface. If you do not need to modify the kernel configuration, select the first option. If
you need to modify the kernel configuration, select the second option.


![p449](img/p449-4.jpg)


5) Then select the kernel branch:
a. current branch will compile the Linux 6.1 kernel.
b. The next branch will compile the Linux 6.6 kernel.


![p449](img/p449-5.jpg)


6) Then select the type of rootfs


![p450](img/p450-2.jpg)


7) Then select the desktop version image.


![p450](img/p450-3.jpg)


8) Compiling the desktop version of the image also requires selecting the type of desktop
environment. Currently, Debian Bookworm mainly maintains the Gnome desktop.


![p450](img/p450-4.jpg)



![p450](img/p450-5.jpg)


Then you can select any additional packages you want to install. Please press Enter
to skip this step.


![p451](img/p451-2.jpg)


9) If you selected to display the kernel configuration menu (the second option) in step 4),
the kernel configuration interface opened via make menuconfig will pop up. You can
directly modify the kernel configuration at this time. After modification, save and exit.
After exiting, the kernel source code will be compiled.


![p452](img/p452-2.jpg)


d. If you do not need to modify the kernel configuration options, you can
temporarily disable the kernel configuration interface by passing
KERNEL_CONFIGURE=no when running the build.sh script.

```console
test@test:~/orangepi-build$ sudo ./build.sh KERNEL_CONFIGURE=no
```

e. Alternatively, you can set KERNEL_CONFIGURE=no in the
orangepi-build/userpatches/config-default.conf configuration file to permanently
disable this feature.
f. If you encounter the following error while compiling the kernel, it's because the
terminal interface on your Ubuntu PC is too small, preventing the make menuconfig
interface from displaying. Please maximize the size of your Ubuntu PC's terminal
and then rerun the build.sh script.


![p452](img/p452-3.jpg)

10) Then it will start compiling the linux image, and the general process of compilation
is as follows:
a. Initialize the compilation environment of Ubuntu PC and install the necessary
software packages for the compilation process
b. Download the source code of the linux kernel (if cached, only update the code)
c. Compile Linux source code and generate deb packages related to Linux
d. Creating a deb package for Linux firmware
e. Create a deb package for the orangepi config tool
f. Create deb packages that support board level support
g. If compiling the desktop version image, desktop related deb packages will also
be created
h. Check if rootfs have been cached. If not, create a new rootfs. If cached,
decompress and use it directly
i. Install the deb package generated earlier into rootfs
j. Make specific settings for different development boards and types of images,
such as pre installing additional software packages, modifying system
configurations, etc
k. Then create boot image and rootfs image files
l. Finally, write the boot image and rootfs image to the image using the dd
command

11) After compiling the image, the following message will be prompted
a. The storage path of the compiled image
[ o.k. ] Done building
[ output/images/orangepi6plus_1.0.2_debian_bookworm_desktop_gnome_linux6.1.4
4/orangepi6plus_1.0.2_debian_bookworm_desktop_gnome_linux6.1.44.img ]
b. Compilation time used
[ o.k. ] Runtime [ 19 min ]
a. The command to repeatedly compile the image can be used to start compiling the
image without selecting through the graphical interface
[ o.k. ] Repeat Build Options [ sudo ./build.sh BOARD=orangepi6plus
BRANCH=current BUILD_OPT=image RELEASE=bookworm
BUILD_MINIMAL=no BUILD_DESKTOP=no KERNEL_CONFIGURE=yes
COMPRESS_OUTPUTIMAGE=sha,xz ]
5. Appendix
