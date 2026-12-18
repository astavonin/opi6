# 3.19. How to install kernel header files


1) The Linux image released by Orange Pi comes with the deb package of the kernel
header file by default, which is stored in /opt/ .
a. Linux6.1 ：

```console
orangepi@orangepi:~$ ls /opt/linux-headers*
/opt/linux-headers-current-cix_x.x.x_arm64.deb
```

b. Linux6.6 ：

```console
orangepi@orangepi:~$ ls /opt/linux-headers*
/opt/linux-headers-next-cix_x.x.x_arm64.deb
```


2) Use the following command to install the kernel header file deb package.
a. Linux6.1 ：

```console
orangepi@orangepi:~$ sudo dpkg -i /opt/linux-headers-current-cix_*_arm64.deb
```

b. Linux6.6 ：

```console
orangepi@orangepi:~$ sudo dpkg -i /opt/linux-headers-next-cix_*_arm64.deb
```


3) After installation, you can see the folder where the kernel header files are located
under /usr/src .
a. Linux6.1 ：

```console
orangepi@orangepi:~$ ls /usr/src
... linux-headers-6.1.44-cix ...
```

b. Linux6.6 ：

```console
orangepi@orangepi:~$ ls /usr/src
... linux-headers-6.6.89-cix ...
```


4) Then you can test the kernel header file using the hello kernel module in the /usr/src
directory.
a. Enter the /usr/src/hello directory.

```console
orangepi@orangepi:~$ cd /usr/src/hello
```

b. 然后使用 make 命令编译 hello 内核模块，编译过程的输出如下所示：
a) Linux6.1 ：

```console
orangepi@orangepi:/usr/src/hello$ sudo make
make -C /lib/modules/6.1.44-cix/build M=/usr/src/hello modules
make[1]: Entering directory '/usr/src/linux-headers-6.1.44-cix'
CC [M] /usr/src/hello/hello.o
MODPOST /usr/src/hello/Module.symvers
CC [M] /usr/src/hello/hello.mod.o
LD [M] /usr/src/hello/hello.ko
make[1]: Leaving directory '/usr/src/linux-headers-6.1.44-cix'
```

b) Linux6.6 ：

```console
orangepi@orangepi:/usr/src/hello$ sudo make
make -C /lib/modules/6.6.89-cix/build M=/usr/src/hello modules
make[1]: Entering directory '/usr/src/linux-headers-6.6.89-cix'
CC [M] /usr/src/hello/hello.o
MODPOST /usr/src/hello/Module.symvers
CC [M] /usr/src/hello/hello.mod.o
LD [M] /usr/src/hello/hello.ko
make[1]: Leaving directory '/usr/src/linux-headers-6.6.89-cix'
```

c. After compilation, the hello.ko kernel module will be generated

```console
orangepi@orangepi:/usr/src/hello$ ls *.ko
hello.ko
```

d. Use the insmod command to insert the hello.ko kernel module into the kernel

```console
orangepi@orangepi:/usr/src/hello$ sudo insmod hello.ko
```

e. Then use the demsg command to view the output of the hello.ko kernel module.
If you can see the following output, it means that the hello.ko kernel module is
loaded correctly.

```console
orangepi@orangepi:/usr/src/hello$ dmesg | grep "Hello"
[ 2096.346444] [2025:12:29 02:14:45][pid:7242,cpu2,insmod] Hello Orange Pi -- init
```

f. The rmmod command can be used to uninstall the hello.ko kernel module

```console
orangepi@orangepi:/usr/src/hello$ sudo rmmod hello
orangepi@orangepi:/usr/src/hello$ dmesg | grep "Hello"
[ 2096.346444] [2025:12:29 02:14:45][pid:7242,cpu2,insmod]Hello Orange Pi -- init
[ 2128.542980] [2025:12:29 02:15:17][pid:7257,cpu3,rmmod] Hello Orange Pi -- exit
```

