# 3.34. How to install and use CasaOS


CasaOS is an open source home cloud system based on the Docker ecosystem,
which allows you to run a variety of home applications such as NAS, home
automation, media server, etc. on your own development board.

### 3.34.1. How to install CasaOS

1) First, you need to install Docker. The Orangepi Pi system has Docker pre-installed, so
you can skip this step. You can use the following command to check the installed Docker
version.

```console
orangepi@orangepi:~$ docker --version
```

2) Download the casaos.sh installation script.

```console
orangepi@orangepi:~$ curl -fsSL https://get.casaos.io > casaos.sh
```


3) Then add the following red code to the casaos.sh installation script to force the use of
domestic links to download and install the required software packages.

```console
orangepi@orangepi:~$ vim casaos.sh
......
# 0 Get download url domain
# To solve the problem that Chinese users cannot access github.
Get_Download_Url_Domain () {
# Use ipconfig.io/country and https://ifconfig.io/country_code to get the country code
REGION=$(${sudo_cmd} curl --connect-timeout 2 -s ipconfig.io/country || echo "")
REGION=China
if [ "${REGION}" = "" ]; then
REGION=$(${sudo_cmd} curl --connect-timeout 2 -s https://ifconfig.io/country_code || echo "")
fi
if [[ "${REGION}" = "China" ]] || [[ "${REGION}" = "CN" ]]; then
CASA_DOWNLOAD_DOMAIN="https://casaos.oss-cn-shanghai.aliyuncs.com/"
fi
}
......
```


4) Run the following command to start installing CasaOS.

```console
orangepi@orangepi:~$ sudo bash casaos.sh
```


5) The installation process of CasaOS is as follows:


![p230](img/p230-2.jpg)


6) When you see the following information printed on the terminal, it means that
CasaOS has been installed.


![p230](img/p230-3.jpg)


7) If you want to uninstall CasaOS, you can use the following command:

```console
orangepi@orangepi:~$ sudo casaos-uninstall
```


### 3.34.2. Usage of CasaOS

1) After installing CasaOS, enter the IP address of the http://development board shown
below in the browser to open CasaOS. If the IP address is not displayed, please check if
the development board is properly connected to the Ethernet cable or WIFI.


![p231](img/p231-2.jpg)


2) After opening CasaOS, a welcome interface will pop up below. Click Go to proceed to
the next step.


![p231](img/p231-3.jpg)


3) When logging into CasaOS for the first time, the login interface will prompt for
setting an account password. In the future, when logging in again, only the interface for
entering the account password will appear. After setting the account password, click
Create to proceed to the next step.


![p232](img/p232-2.jpg)


4) Click Accept directly on the interface below to proceed to the next step.


![p232](img/p232-3.jpg)


5) Then you will enter the main page of CasaOS. There are three icons in the upper left
corner for setting functions. The left side is the performance panel, which displays the
current time and status information of CPU, RAM, storage, and network. The right side is
the function panel, which has search, application, and other functions.


![p233](img/p233-2.jpg)


6) Click on the first icon in the upper left corner to change your account and password.


![p233](img/p233-3.jpg)


7) Click on the second icon to set up basic functions.


![p234](img/p234-2.jpg)


8) The third icon in the upper left corner mainly has two functions, which are to open
terminal mode and view log information. When opening the terminal, you need to enter
your account and password. Here, the account and password refer to the Linux system
account and password of the development board, and the default port number is 22 .


![p234](img/p234-3.jpg)


9) Then click Connect to enter the command line interface:


![p235](img/p235-2.jpg)


10) Another function under the third icon is to view CasaOS logs. Click on Logs to enter,
and the interface is shown below:


![p235](img/p235-3.jpg)


11) Click on the Widget Settings in the bottom left corner to open or close widgets on
the main page.


![p236](img/p236-2.jpg)


12) Click on the APP Store in the main interface to open the App Center.


![p236](img/p236-3.jpg)


13) The interface of the application center is shown below, where you can select the
application you want to use for installation.


![p237](img/p237-2.jpg)


If the installation speed of the application is slow, you can try switching the
Docker image source. The steps are as follows:

1. Add the following configuration file to set the Docker image source to
https://docker.1ms.run If this source is invalid, you can search for other available
and fast sources on Baidu.

```console
orangepi@orangepi:~$ sudo vim /etc/docker/daemon.json
{
"registry-mirrors": ["https://docker.1ms.run"]
}
```


2. Then restart the Docker service.

```console
orangepi@orangepi:~$ sudo systemctl daemon-reload
orangepi@orangepi:~$ sudo systemctl restart docker
```


14) The installed application will be displayed in the APP on the main interface.


![p238](img/p238-2.jpg)


15) Click on Files in the main interface to open the built-in file system of CasaOS, and
then you can upload and save files.
Please ensure that other devices and development boards are on the same LAN.


![p238](img/p238-3.jpg)


16) The interface after opening Files is shown below:


![p239](img/p239-2.jpg)


17) Then click Upload or Create to select a file or folder for uploading.


![p239](img/p239-3.jpg)

