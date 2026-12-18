# 3.28. SMPlayer Video Hardware Decoding Testing Method


1) Install SMPlayer player with the following command:

```console
orangepi@orangepi:~$ sudo apt-get update
orangepi@orangepi:~$ sudo apt install -y smplayer
```

2) The hardware decoding formats supported by SMPlayer player are as follows:
a. Video hardware decoding - AV1
b. Video hardware decoding - H.264
c. Video hardware decoding - HEVC
d. Video hardware decoding - VP8
e. Video hardware decoding - VP9

3) The collection of test videos is test-videos.tar.gz, which can be downloaded from the
official tool on the download page of the development board:
http://www.orangepi.cn/html/hardWare/computerAndMicrocontrollers/service-and-
support/Orange-Pi-6-Plus.html


![p199](img/p199-2.jpg)


4) After downloading, please upload est_videos.tar.gz to the HOME directory of your
Linux system and extract it.

```console
orangepi@orangepi:~$ tar zxf test_videos.tar.gz
orangepi@orangepi:~$ ls test_videos
Big_Buck_Bunny_1080_10s_30MB_av1.mp4
Big_Buck_Bunny_h263.3gp
video_1080_10s_30MB_vp8.webm
video_1080p_30fps_MPEG-2.mpg
Big_Buck_Bunny_1080_10s_30MB_h264.mp4
video_1080_10s_30MB_h265.mp4
video_1080_10s_30MB_vp9.webm
video_1080p_30fps_MPEG-4.avi
```


5) Open SMPlayer player.


![p200](img/p200-2.jpg)


6) The interface displayed after opening SMPlayer player is as follows:


![p200](img/p200-3.jpg)


7) Then set up the SMPlayer player to open the hard decoding playback, as follows:
a. Right clicking on the SMPlayer player interface will bring up the settings
interface shown in the following figure.


![p201](img/p201-2.jpg)


b. Then select Options and open Perferences .


![p201](img/p201-3.jpg)


c. Then open the MPlayer/mpv tab in Advanced .


![p201](img/p201-4.jpg)


d. Then fill in --hwdec=yes in the Options and click OK to confirm.
Note that for Ubuntu 24.04 system, please fill in --hwdec=auto.


![p202](img/p202-2.jpg)


8) Then you can enter the directory where the test video is located and play the video file.
The specific steps are as follows:
a. Open the file manager.


![p202](img/p202-3.jpg)


b. Then enter the test_videos folder.


![p203](img/p203-2.jpg)


c. Then select the video file you want to test and right-click.


![p203](img/p203-3.jpg)


d. Then select Open Witch... 。


![p203](img/p203-4.jpg)


e. Then select SMPlayer and click Open to play the video.


![p204](img/p204-2.jpg)


9) The test videos corresponding to AV1, H.264, HEVC, VP8, and VP9 are shown
below:
video format Corresponding test video files
AV1 Big_Buck_Bunny_1080_10s_30MB_av1.mp4
H.264 Big_Buck_Bunny_1080_10s_30MB_h264.mp4
HEVC video_1080_10s_30MB_h265.mp4
VP9 video_1080_10s_30MB_vp9.webm
VP8 video_1080_10s_30MB_vp8.webm

10) When testing, you can open another terminal and enter the following command. If
you can see that VPU Utilization is in use and calls the corresponding decoder format, it
indicates that the hardware decoding is working properly.
a. AV1 ：

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 14.80%
17:23:46 09:23:46 ~ 09:23:46 [ffff5ff61c2d4138] P2 AV1 decoder 1920x1080 202
frames, current fps 28.49, average fps 31.09
```

b. H.264 ：

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 33.85%
17:37:25 09:37:22 ~ 09:37:25 [ffff5ff70e218138] P2 H.264 decoder 1920x1080 300
frames, current fps 32.57, average fps 30.86
```

c. HEVC ：

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 21.71%
17:37:33 09:37:32 ~ 09:37:33 [ffff5ff70dd50138] P2 HEVC decoder 1920x1080 215
frames, current fps 30.39, average fps 32.01
```

d. VP9 ：

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 12.00%
17:37:43 09:37:43 ~ 09:37:43 [ffff5ff70d284138] P2 VP9 decoder 1920x1080 213
frames, current fps 30.92, average fps 32.36
```

e. VP8 ：

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 11.23%
17:37:53 09:37:53 ~ 09:37:53 [ffff5ff637b08138] P2 VP8 decoder 1920x1080 210
frames, current fps 28.87, average fps 29.65
```

