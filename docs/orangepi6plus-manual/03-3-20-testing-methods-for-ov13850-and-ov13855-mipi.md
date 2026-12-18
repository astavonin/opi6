# 3.20. Testing Methods for OV13850 and OV13855 MIPI

Cameras

Currently the development board supports two MIPI cameras, OV13850 and
OV13855. The specific pictures are shown below ：
a. 13MP OV13850 camera with MIPI interface


![p164](img/p164-2.jpg)


b. 13MP OV13855 camera with MIPI interface


![p164](img/p164-3.jpg)


The adapter board and FPC cable used by the OV13850 and OV13855 cameras are
the same, but the two cameras connect to the adapter board in different locations. The
FPC cable is shown in the figure below. Please note that the FPC cable has a direction:
the end marked " TO MB " should be plugged into the camera port on the development
board, and the end marked " TO CAMERA " should be plugged into the camera adapter
board.


![p164](img/p164-4.jpg)


There are three camera interfaces on the camera adapter board. Only one can be used
at a time, as shown in the figure below. ：
a. Interface 1 is connected to the OV13850 camera
b. Interface 2 is connected to the OV13855 camera
c. Interface 3 is not used, so just ignore it.


![p165](img/p165-2.jpg)


There are two camera interfaces on the development board, numbered CAM1 and
CAM2, and their locations are shown below: ：


![p165](img/p165-3.jpg)


The method of plugging the camera adapter board into the camera interface of the
development board is shown below. Note that both CAM1 and CAM2 interfaces can
connect to OV13850 and OV13855 cameras, and can also connect two cameras of the
same model or different models at the same time.
a. The method of connecting the CAM1 interface to the camera is as follows ：


![p165](img/p165-4.jpg)


b. The method of connecting the CAM2 interface to the camera is as follows ：


![p165](img/p165-5.jpg)

After connecting the camera to the development board, we can use the following
method to test the camera ：
a. Use the following command to ensure that the armcb_isp_v4l2.ko kernel module
has been loaded normally.

```console
orangepi@orangepi:~$ lsmod | grep isp_v4l2
armcb_isp_v4l2 233472 1
```

b. Then set the parameters of the isp_app program ：
a) If testing a single CAM1 camera , ensure that the parameter following
isp_app in isp-daemon.service is -s 0 . If you have modified isp-daemon.service ,
reboot the system for the changes to take effect. If you have not modified anything,
rebooting is not necessary.

```console
orangepi@orangepi:~$ sudo vim /lib/systemd/system/isp-daemon.service
[Unit]
Description=ISP Daemon
After=network.target load-isp-modules.service
```


[Service]
Type=simple
Environment=LD_LIBRARY_PATH="/usr/share/cix/lib"
ExecStart=/usr/bin/isp_app -s 0 &
Restart=always
RestartSec=1
StartLimitInterval=10
StartLimitBurst=5

[Install]
WantedBy=multi-user.target
b) If testing a single CAM2 camera , ensure that the parameter following
isp_app in isp-daemon.service is -s 1 . If you have modified isp-daemon.service ,
reboot the system for the changes to take effect. If you have not modified anything,
rebooting is not necessary.

```console
orangepi@orangepi:~$ sudo vim /lib/systemd/system/isp-daemon.service
[Unit]
Description=ISP Daemon
After=network.target load-isp-modules.service
```


[Service]
Type=simple
Environment=LD_LIBRARY_PATH="/usr/share/cix/lib"
ExecStart=/usr/bin/isp_app -s 1 &
Restart=always
RestartSec=1
StartLimitInterval=10
StartLimitBurst=5

[Install]
WantedBy=multi-user.target
c) If testing the CAM1 and CAM2 dual cameras , ensure that the parameter
following isp_app in isp-daemon.service is -m 2 . If you have modified
isp-daemon.service , reboot the system for the changes to take effect. If you have not
modified anything, reboot is not necessary.

```console
orangepi@orangepi:~$ sudo vim /lib/systemd/system/isp-daemon.service
[Unit]
Description=ISP Daemon
After=network.target load-isp-modules.service
```


[Service]
Type=simple
Environment=LD_LIBRARY_PATH="/usr/share/cix/lib"
ExecStart=/usr/bin/isp_app -m 2 &
Restart=always
RestartSec=1
StartLimitInterval=10
StartLimitBurst=5

[Install]
WantedBy=multi-user.target
c. Make sure isp_app is running. If you can see the output of /usr/bin/isp_app , it is
running properly.

```console
orangepi@orangepi:~$ pgrep -a isp_app
3528 /usr/bin/isp_app -s 0 &
```

d. Run the v4l2_videos.sh script to ensure that you can see the two devices
armcb-00-vid-cap and armcb-01-vid-cap in the output.
a) The output of the Linux 6.1 kernel system is shown below, where
armcb-00-vid-cap corresponds to CAM1, and the video node in the output below is
/dev/video1. armcb-01-vid-cap corresponds to CAM2, and the video node in the
output below is /dev/video3 .

```console
orangepi@orangepi:~$ sudo v4l2_videos.sh
Video Device and Name Correspondence:
=====================================
/dev/video0 : armcb-config
/dev/video1 : armcb-00-vid-cap
/dev/video2 : armcb-02-vid-cap
/dev/video3 : armcb-01-vid-cap
/dev/video4 : mvxdec
/dev/video5 : mvxenc
```

b) The output of the Linux 6.6 kernel system is shown below, where
armcb-00-vid-cap corresponds to CAM1, and the video node in the output below is
/dev/video9 ; armcb-01-vid-cap corresponds to CAM2, and the video node in the
output below is /dev/video8.

```console
orangepi@orangepi:~$ sudo v4l2_videos.sh
Video Device and Name Correspondence:
=====================================
/dev/video0 : mvxdec
/dev/video1 : mvxenc
/dev/video2 : armcb-config
/dev/video3 : cix-bridge.0.capture
/dev/video7 : armcb-02-vid-cap
/dev/video8 : armcb-01-vid-cap
/dev/video9 : armcb-00-vid-cap
```


e. Open another terminal on the desktop and run the camera test script.
a) Connect only one camera and test the CAM1 interface with the following
command ：

```console
orangepi@orangepi:~$ cam1_test.sh
```

b) Connect only one camera and test the CAM2 interface with the following
command ：

```console
orangepi@orangepi:~$ cam2_test.sh
```

c) Connect two cameras and test the CAM1 and CAM2 interfaces using the
following commands ：

```console
orangepi@orangepi:~$ dual_cam_test.sh
```

f. Then you can see the camera preview. Note that if you test two cameras, the
preview images will overlap. Use the mouse to drag the preview image of one
camera to see the preview image of the other camera


![p169](img/p169-2.jpg)


If the camera does not display any image, please check whether the socket
connecting the camera to the development board is loose
