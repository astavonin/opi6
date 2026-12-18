# 3.36. Usage of ZFS file system


Note that the content of this section only applies to systems with the
Linux 6.1 kernel; it cannot be used on systems with the Linux 6.6 kernel.

### 3.36.1. Method of installing ZFS

Before installing ZFS, the kernel header file needs to be installed first. Please refer to
the instructions in the section on installing kernel header files for the method of
installing kernel header files .

In Debian 12, zfs can be directly installed using the following command. Once again,
it is important to ensure that the deb package of the kernel header files is installed
on the system before installation.

```console
orangepi@orangepi:~$ sudo apt install -y zfsutils-linux zfs-dkms
```

Note that the content of this section is only applicable to Linux 6.1 kernel
systems. Linux 6.6 kernel systems will report the following error:


![p240](img/p240-2.jpg)


During the installation process, the following interface will pop up. Simply press
Enter.


![p240](img/p240-3.jpg)


The printed information after installation is as follows:


![p241](img/p241-2.jpg)


You can use the following command to see the kernel modules related to zfs:

```console
orangepi@orangepi:~$ ls /lib/modules/*/updates/dkms
icp.ko zavl.ko zfs.ko znvpair.ko zzstd.ko
spl.ko zcommon.ko zlua.ko zunicode.ko
```


Using lsmod, you can see that the zfs kernel module will automatically load:

```console
orangepi@orangepi:~$ lsmod | grep zfs
zfs 3051520 0
zunicode 335872 1 zfs
zzstd 442368 1 zfs
zlua 163840 1 zfs
zcommon 90112 1 zfs
znvpair 106496 2 zfs,zcommon
zavl 20480 1 zfs
icp 237568 1 zfs
spl 106496 6 zfs,icp,zzstd,znvpair,zcommon,zavl
```


Use the following command to view the version number of zfs:

```console
orangepi@orangepi:~$ zfs version
zfs-2.2.99-687_gb3b749161
zfs-kmod-2.2.99-687_gb3b749161
```


### 3.36.2. Method for Creating ZFS Pool

ZFS is based on storage pools, where we can add multiple storage devices to the
pool and allocate storage space from it. Here we use files as virtual disks for
demonstration.

1) Create two 1GB virtual disk image files.

```console
orangepi@orangepi:~$ sudo mkdir /tmp/zfs-test
orangepi@orangepi:~$ cd /tmp/zfs-test
orangepi@orangepi:/tmp/zfs-test$ sudo dd if=/dev/zero of=disk1.img bs=1M count=1024
orangepi@orangepi:/tmp/zfs-test$ sudo dd if=/dev/zero of=disk2.img bs=1M count=1024
```


2) The created file is as follows:

```console
orangepi@orangepi:/tmp/zfs-test$ ls
disk1.img disk2.img
```


3) Associate the virtual disk image file with the loop device.

```console
orangepi@orangepi:/tmp/zfs-test$ sudo losetup /dev/loop0 disk1.img
orangepi@orangepi:/tmp/zfs-test$ sudo losetup /dev/loop1 disk2.img
```


4) View associated loop devices.

```console
orangepi@orangepi:/tmp/zfs-test$ sudo losetup -a
/dev/loop1: [66306]:2095155 (/tmp/zfs-test/disk2.img)
/dev/loop0: [66306]:2095154 (/tmp/zfs-test/disk1.img)
```


5) Then a ZFS image pool can be created using virtual disks.

```console
orangepi@orangepi:~$ sudo zpool create -f vpool mirror /dev/loop0 /dev/loop1
```


6) The command to view the detailed status of the pool is as follows:

```console
orangepi@orangepi:~$ sudo zpool status vpool
pool: vpool
state: ONLINE
config:
```


NAME STATE READ WRITE CKSUM
vpool ONLINE 0 0 0
mirror-0 ONLINE 0 0 0
loop0 ONLINE 0 0 0
loop1 ONLINE 0 0 0

errors: No known data errors

7) The command to view the pool topology structure is as follows:

```console
orangepi@orangepi:~$ sudo zpool list -v
```



![p243](img/p243-2.jpg)


8) Executing df -h shows that the vpool pool is mounted to the /vpool directory.

```console
orangepi@orangepi:~$ df -h | grep vpool
vpool 832M 128K 832M 1% /vpool
```


9) The following command shows that the file system type of vpool is zfs.

```console
orangepi@orangepi:~$ mount | grep vpool
vpool on /vpool type zfs (rw,xattr,noacl)
```


10) Then we can test copying a file to the ZFS pool.

```console
orangepi@orangepi:~$ sudo cp -v /opt/video_h265.mp4 /vpool/
'/opt/video_h265.mp4' -> '/vpool/video_h265.mp4'
```


### 3.36.3. Testing the Data De duplication Function of ZFS

1) The following command can be used to view the status of ZFS data deduplication
function, which is turned off by default.

```console
orangepi@orangepi:~$ sudo zfs get dedup vpool
NAME PROPERTY VALUE SOURCE
vpool dedup off default
```


2) The following command can be used to enable the ZFS data deduplication function.

```console
orangepi@orangepi:~$ sudo zfs set dedup=on vpool
```

3) Then perform a simple test by executing the following command to generate a random
file of 1MB size in the vpool folder.

```console
orangepi@orangepi:~$ cd /vpool/
orangepi@orangepi:/vpool$ sudo dd if=/dev/urandom of=test.bin bs=1M count=1
```


4) Then use the following command to copy 100 copies of the test.bin file

```console
orangepi@orangepi:/vpool$ for ((i=0; i<100; i++)); do sudo cp test.bin $i.test.bin; done
```



![p244](img/p244-2.jpg)


5) Then using du -h , it can be seen that there is a total of 102M data in the vpool pool at
present.

```console
orangepi@orangepi:/vpool$ du -h
102M .
```


6) However, using the zpool list command to check that only 1.47M of space was used
in the vpool pool indicates that the data deduplication function is effective. Because these
101 files are all duplicates, ZFS only stores one copy when multiple files contain the
same data. Furthermore, from the value of DEDUP , it can be seen that the deduplication
rate has reached 101.00x .

```console
orangepi@orangepi:/vpool$ zpool list
```



![p244](img/p244-3.jpg)


### 3.36.4. Testing the Data Compression Function of ZFS

1) First, turn off the data compression function.

```console
orangepi@orangepi:/vpool$ sudo zfs set compression=off vpool
```


2) By using the following command, you can see that the data compression function is in
the off state.

```console
orangepi@orangepi:/vpool$ sudo zfs get compression vpool
NAME PROPERTY VALUE SOURCE
vpool compression off local
```


3) The amount of disk space saved by compression may vary for different types of data.
Here, we choose a plain text file with a relatively large compression ratio for data
compression testing. Use the following command to create a plain text file in the vpool
pool.

```console
orangepi@orangepi:~$ cd /vpool/
orangepi@orangepi:/vpool$ sudo sh -c 'yes "ABCDEF" | head -10000000 > test.txt'
```


4) Before enabling the data compression function, the test.txt file that can be seen
through the zpool list command occupies 67M of space in the ZFS pool, which is
consistent with its actual size.

```console
orangepi@orangepi:/vpool$ zpool list
```



![p245](img/p245-2.jpg)


5) The compression ratio obtained by using the following command is 1, which means
there is no compression.

```console
orangepi@orangepi:/vpool$ sudo zfs get compressratio vpool
NAME PROPERTY VALUE SOURCE
vpool compressratio 1.00x -
```


6) Then enable data compression function in the vpool pool.

```console
orangepi@orangepi:/vpool$ sudo zfs set compression=lz4 vpool
```


7) At this point, using the following command will show that the data compression
function is in the lz4 state.

```console
orangepi@orangepi:/vpool$ sudo zfs get compression vpool
NAME PROPERTY VALUE SOURCE
vpool compression lz4 local
```


8) Then execute the following command to regenerate the test.txt file.

```console
orangepi@orangepi:/vpool$ sudo sh -c 'yes "ABCDEF" | head -10000000 > test.txt'
```

9) At this point, the test.txt file visible through the zpool list command only occupies a
few hundred KB of space in the ZFS pool, indicating that the data has been compressed.

```console
orangepi@orangepi:/vpool$ zpool list
```



![p246](img/p246-2.jpg)


10) The compression ratio obtained by using the following command is over 111.

```console
orangepi@orangepi:/vpool$ sudo zfs get compressratio vpool
NAME PROPERTY VALUE SOURCE
vpool compressratio 111.12x -
```

