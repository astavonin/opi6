# 3.30. How to set up the Chinese environment and install the

Chinese input method

### 3.30.1. Ubuntu 24.04 System Installation Method

1) Open the settings.


![p207](img/p207-3.jpg)


2) Then find and enter Region & Language 。


![p208](img/p208-2.jpg)


3) Then click on the Manage Installed Languages option.


![p208](img/p208-3.jpg)


4) Then click Install , enter the password, and wait for the installation to complete.


![p208](img/p208-4.jpg)

5) Then please use the left mouse button to select Chinese (China) and hold it down,
then drag it up to the beginning position. The display after dragging is as shown in the
following figure:


![p209](img/p209-2.jpg)


6) Then select Apply System-Wide to apply the Chinese settings to the entire system.


![p209](img/p209-3.jpg)


7) Then restart the Linux system for the configuration to take effect.

8) After logging back into the system, please choose not to ask me again on the
interface below, and then decide whether to update the standard folder to Chinese
according to your preferences.


![p210](img/p210-2.jpg)


9) Then you can see that the desktop is all displayed in Chinese


![p210](img/p210-3.jpg)


10) 然后打开设置→键盘→添加输入源 (A)... 。


![p210](img/p210-4.jpg)

11) 然后选择汉语。


![p211](img/p211-2.jpg)


12) 然后添加拼音输入法。


![p211](img/p211-3.jpg)


13) 添加后的显示如下所示，然后就可以退出设置了。


![p211](img/p211-4.jpg)


14) At this point, the status bar in the upper right corner will display the icon of the
current input method, which defaults to English.


![p211](img/p211-5.jpg)


15) You can switch to Chinese input method by using Win+Space shortcut key.


![p212](img/p212-2.jpg)


16) Then you can input Chinese.


![p212](img/p212-3.jpg)


### 3.30.2. Installation Method for Diaban 12 System

1) Install the following software package.

```console
orangepi@orangepi:~$ sudo apt install -y locales fcitx5 fcitx5-rime fcitx5-config-qt
orangepi@orangepi:~$ sudo apt install -y fcitx5-chinese-addons
```


2) Run the following command to generate Chinese locales .

```console
orangepi@orangepi:~$ sudo dpkg-reconfigure locales
```


3) Use the down arrow key to navigate to the bottom, then use the space bar to select
zh_CN.UTF-8 UTF-8


![p212](img/p212-4.jpg)


4) Then select <OK> and press Enter to confirm.


![p213](img/p213-2.jpg)


5) Then select zh_CN.UTF-8 UTF-8 as the default locale environment.


![p213](img/p213-3.jpg)


6) Select OK and press Enter.


![p213](img/p213-4.jpg)


7) Then set the system to Chinese.

```console
orangepi@orangepi:~$ sudo update-locale LANG=zh_CN.UTF-8 \
LANGUAGE=zh_CN:zh LC_ALL=zh_CN.UTF-8 LC_MESSAGES=zh_CN.UTF-8
```


8) Then set fcitx5 to start automatically at boot. Please execute the following command
under the orangepi user.

```console
orangepi@orangepi:~$ mkdir -p ~/.config/autostart
orangepi@orangepi:~$ vim ~/.config/autostart/fcitx5.desktop
[Desktop Entry]
Type=Application
Name=Fcitx5
Comment=Fcitx5 Input Method
Exec=fcitx5
TryExec=fcitx5
Icon=fcitx5
Categories=System;
StartupNotify=false
X-GNOME-Autostart-Delay=2
orangepi@orangepi:~$ chmod +x ~/.config/autostart/fcitx5.desktop
```


9) Then restart the system to make the configuration take effect.

```console
orangepi@orangepi:~$ sudo reboot
```


10) After re-entering the system, please select " Do not ask me again " in the interface
below, and then decide whether to update the standard folder to Chinese according to
your preference. It is recommended to keep the old name .


![p214](img/p214-2.jpg)

11) Then you can see that the desktop is displayed in Chinese.


![p215](img/p215-2.jpg)


12) Then open the Fcitx5 configuration program.


![p215](img/p215-3.jpg)


13) Then find Pinyin input method among the available input methods and select it.


![p216](img/p216-2.jpg)


14) Then click the left arrow key in the middle to add the Pinyin input method to the
current input method.


![p216](img/p216-3.jpg)


15) Then click OK.


![p217](img/p217-2.jpg)


16) Then you can open a text editor to test the Chinese input method. The opening
method is as shown below:


![p217](img/p217-3.jpg)


17) After opening the text editor, the default input method is still English. We can switch
to the Chinese input method using the Ctrl+Space shortcut key, and then we can enter
Chinese.


![p218](img/p218-2.jpg)

