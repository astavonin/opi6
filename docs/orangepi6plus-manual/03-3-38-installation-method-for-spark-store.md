# 3.38. Installation Method for Spark Store


The Spark App Store solves the problem of Linux users obtaining applications by
integrating dispersed resources and providing massive software download and installation
functions.

1) Open a browser on the system desktop of the development board.


![p248](img/p248-2.jpg)


2) Open the website below in a browser.
https://www.spark-app.store/download

3) Then choose the ARM64 architecture.


![p248](img/p248-3.jpg)


4) Then download the latest version of the installation package.


![p249](img/p249-2.jpg)


5) The downloaded installation package is shown below:

```console
orangepi@orangepi:~$ ls /home/orangepi/Downloads/
spark-store_x.x.x_arm64.deb
```


6) Then use the following command to install the Spark App Store.

```console
orangepi@orangepi:~$ sudo apt install -y ./Downloads/spark-store_*_arm64.deb
```


7) The installed Spark app store is shown below:


![p249](img/p249-3.jpg)


8) The interface of the Spark App Store after opening is as follows:


![p250](img/p250-2.jpg)


9) Then you can search for the application you want to install, such as using the
following steps to install WPS Office:
Note that there is an issue with creating new documents for WPS installed using
this method on Ubuntu 24.04 system. This method is only recommended for use on
the Debian 12 system.
a. Find WPS Office in Office and use the left mouse button to select it.


![p250](img/p250-3.jpg)

b. Then click on Download and Install .


![p251](img/p251-2.jpg)


c. The installed WSP is shown below:


![p251](img/p251-3.jpg)


d. The interface of WPS Writer after opening is as follows:


![p252](img/p252-2.jpg)


10) Note that not all applications in the Spark App Store can be installed and used. You
can try more, and for applications that cannot be used, you can only wait for the store's
official repair and update.
