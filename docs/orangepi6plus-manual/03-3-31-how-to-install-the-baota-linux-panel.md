# 3.31. How to install the Baota Linux Panel


Baota Linux Panel is a server management software that improves operation
and maintenance efficiency. It supports more than 100 server management functions
such as LAMP/LNMP/cluster/monitoring/website/FTP/database/JAVA, etc. (Excerpt
from Baota official website )

1) Then enter the following command in the Linux system to start the installation of the
Baota.

```console
orangepi@orangepi:~$ sudo install_bt_panel.sh
```


2) The Baota installation program will then prompt you whether to install Bt-Panel to
the /www folder. Just enter y.
+----------------------------------------------------------------------
| Bt-WebPanel FOR CentOS/Ubuntu/Debian
+----------------------------------------------------------------------
| Copyright © 2015-2099 BT-SOFT(http://www.bt.cn) All rights reserved.
+----------------------------------------------------------------------
| The WebPanel URL will be http://SERVER_IP:8888 when installed.
+----------------------------------------------------------------------

Do you want to install Bt-Panel to the /www directory now?(y/n): y

3) Then all you have to do is wait patiently. When you see the following printed
information output by the terminal, it means that the Baota has been installed. The entire
installation process takes about a few minutes, which may vary depending on the network
speed.


![p219](img/p219-2.jpg)


4) At this time, enter the intranet panel address shown above in the browser to open the
login interface of the Baota Linux panel, and then enter the username and password
shown in the above picture in the corresponding positions to log in to Baota.


![p219](img/p219-3.jpg)


5) After successfully logging into the Baota, the following welcome interface will pop up.
First, please read the user instructions in the middle and drag them to the bottom. Then
you can select "I have agreed and read the "User Agreement"", and then click "Enter
Panel" to enter the Baota.


![p220](img/p220-2.jpg)


6) After entering the Bt, you will be prompted to bind your account on the Bt official
website. If you do not have an account, you can go to the Bt official website
( https://www.bt.cn ) to register one.


![p220](img/p220-3.jpg)


7) The final interface is shown in the figure below. You can intuitively see some status
information of the development board's Linux system, such as load status, CPU usage,
memory usage, and storage space usage.


![p221](img/p221-2.jpg)


8) In Baota's software store, you can install software such as Apache, MySQL, and PHP,
and you can also deploy various applications with one click. Please explore this function
on your own, and I will not demonstrate it one by one here.


![p221](img/p221-3.jpg)


9) Baota command line tool test.


![p222](img/p222-2.jpg)


10) For more functions of the Baota, please refer to the following information to explore
it yourself.
User Manual ： http://docs.bt.cn
Forum Address ： https://www.bt.cn/bbs
GitHub Link ： https://github.com/aaPanel/BaoTa
