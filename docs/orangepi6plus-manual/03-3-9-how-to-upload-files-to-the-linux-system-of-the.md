# 3.9. How to upload files to the Linux system of the

development board

### 3.9.1. How to upload files from Ubuntu PC to the Linux system of the

development board

3.9.1.1. How to upload files using the scp command

1) Use the scp command to upload files from the Ubuntu PC to the Linux system of the
development board. The specific commands are as follows
a. file_path ： Need to be replaced with the path of the file to be uploaded
b. orangepi ： This is the user name of the development board's Linux system. You
can also replace it with other names, such as root.
c. 192.168.xx.xx: The IP address of the development board. Please modify it
according to the actual situation.
d. /home/orangepi: The path in the Linux system of the development board can
also be modified to other paths

```console
test@test:~$ scp file_path orangepi@192.168.xx.xx:/home/orangepi/
```


2) If you want to upload a folder, you need to add the -r parameter

```console
test@test:~$ scp -r dir_path orangepi@192.168.xx.xx:/home/orangepi/
```


3) There are more uses for scp. Please use the following command to view the man page

```console
test@test:~$ man scp
```


3.9.1.2. How to upload files using FileZilla

1) First install filezilla in your Ubuntu PC

```console
test@test:~$ sudo apt install -y filezilla
```


2) Then open filezilla using the following command

```console
test@test:~$ filezilla
```


3) The interface after opening FileZilla is as follows. At this time, the remote site on the
right is empty.


![p93](img/p093-2.jpg)


4) The method of connecting the development board is shown in the figure below


![p93](img/p093-3.jpg)


5) Then select Save Password and click OK


![p94](img/p094-2.jpg)


6) Then select Always trust this host and click OK


![p94](img/p094-3.jpg)


7) After the connection is successful, you can see the directory structure of the
development board's Linux file system on the right side of the filezilla software


![p94](img/p094-4.jpg)


8) Then select the path to upload to the development board on the right side of the
FileZilla software, then select the file to be uploaded in the Ubuntu PC on the left side of
the FileZilla software, right-click the mouse, and then click the Upload option to start
uploading the file to the development board.


![p95](img/p095-2.jpg)


9) After uploading, you can check the uploaded files in the corresponding path of the
development board Linux system.

10) The method of uploading folders is the same as that of uploading files, so I will not
go into details here.

### 3.9.2. . How to upload files from Windows PC to the Linux system of

the development board

3.9.2.1. How to upload files using FileZilla

1) First download the installation file of the Windows version of the filezilla software.
The download link is as follows
https://filezilla-project.org/download.php?type=client


![p96](img/p096-2.jpg)


2) The downloaded installation package is as follows, then double-click to install it
directly
FileZilla_3.69.3_win64_sponsored2-setup.exe

3) The interface after opening FileZilla is as follows. At this time, the remote site on the
right is empty.


![p96](img/p096-3.jpg)


4) The method of connecting the development board is shown in the figure below:


![p97](img/p097-2.jpg)


5) Then select Save Password and click OK


![p97](img/p097-3.jpg)


6) Then select Always trust this host and click OK


![p97](img/p097-4.jpg)


7) After the connection is successful, you can see the directory structure of the
development board's Linux file system on the right side of the filezilla software


![p98](img/p098-2.jpg)


8) Then select the path to upload to the development board on the right side of the
filezilla software, then select the file to upload in the Windows PC on the left side of the
filezilla software, right-click the mouse, and then click the upload option to start
uploading the file to the development board


![p99](img/p099-2.jpg)


9) After uploading, you can check the uploaded files in the corresponding path of the
development board Linux system.

10) The method of uploading folders is the same as that of uploading files, so I will not
go into details here.
