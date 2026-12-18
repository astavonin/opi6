# 3.27. Test Method for MPV Video Hardware Decoding


1) If you are using a Linux 6.1 kernel system, you need to install the MPV player. The
Linux 6.6 kernel system has it pre-installed by default and does not need to be installed
manually. The steps are as follows:

```console
orangepi@orangepi:~$ sudo apt-get update
orangepi@orangepi:~$ sudo apt-get install -y mpv
```


2) The hardware decoding formats supported by the MPV player are as follows:
a. Video hardware decoding - AV1
b. Video hardware decoding - H.264
c. Video hardware decoding - HEVC
d. Video hardware decoding - VP8
e. Video hardware decoding - VP9

3) The test video collection is test_videos.tar.gz, which can be downloaded from the
official tools section of the development board's documentation download page:
http://www.orangepi.cn/html/hardWare/computerAndMicrocontrollers/service-and-
support/Orange-Pi-6-Plus.html


![p195](img/p195-2.jpg)


4) After downloading, please upload test_videos.tar.gz to the HOME directory of your
Linux system and then extract it.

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


5) The test videos for AV1, H.264, HEVC, and VP9 are shown below. ：
Video format Corresponding test video file
AV1 Big_Buck_Bunny_1080_10s_30MB_av1.mp4
H.264 Big_Buck_Bunny_1080_10s_30MB_h264.mp4
HEVC video_1080_10s_30MB_h265.mp4
VP9 video_1080_10s_30MB_vp9.webm
VP8 video_1080_10s_30MB_vp8.webm
6) The MPV method for testing AV1 hardware decoding video is as follows. Note that
the following commands must be executed in a terminal on the Linux system
desktop.
a. Navigate to the directory containing the test videos.

```console
orangepi@orangepi:~$ cd test_videos
```

b. Use the following command to play a video in AV1 format.
a) Debian12

```console
orangepi@orangepi:~/test_videos$ mpv --hwdec=yes \
Big_Buck_Bunny_1080_10s_30MB_av1.mp4
```

b) Ubuntu24.04

```console
orangepi@orangepi:~/test_videos$ mpv --hwdec=auto \
Big_Buck_Bunny_1080_10s_30MB_av1.mp4
```

c. When testing, open another terminal and enter the following command. If you
can see VPU Utilization is in use and the AV1 decoder is called, it means that
AV1 hardware decoding is working properly.

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 14.80%
17:23:46 09:23:46 ~ 09:23:46 [ffff5ff61c2d4138] P2 AV1 decoder 1920x1080 202
frames, current fps 28.49, average fps 31.09
VPU Utilization: 14.80%
```


7) The MPV method for testing H264 hard decoding video is as follows ：
a. Navigate to the directory containing the test videos.

```console
orangepi@orangepi:~$ cd test_videos
```

b. Use the following command to play videos in H264 format.
a) Debian12

```console
orangepi@orangepi:~/test_videos$ mpv --hwdec=yes \
Big_Buck_Bunny_1080_10s_30MB_h264.mp4
```

b) Ubuntu24.04

```console
orangepi@orangepi:~/test_videos$ mpv --hwdec=auto \
Big_Buck_Bunny_1080_10s_30MB_h264.mp4
```

c. During testing, you can open another terminal and enter the following command.
If you can see that VPU Utilization is in use and H264 decoder is being called,
it means that H264 hardware decoding is working properly.

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 33.85%
17:37:25 09:37:22 ~ 09:37:25 [ffff5ff70e218138] P2 H.264 decoder 1920x1080 300
frames, current fps 32.57, average fps 30.86
```


8) The method for testing HEVC hardware decoding video using MPV is as follows: ：
a. Navigate to the directory containing the test videos.

```console
orangepi@orangepi:~$ cd test_videos
```

b. Use the following command to play HEVC format videos.
a) Debian12

```console
orangepi@orangepi:~/test_videos$ mpv --hwdec=yes \
video_1080_10s_30MB_h265.mp4
```

b) Ubuntu24.04

```console
orangepi@orangepi:~/test_videos$ mpv --hwdec=auto \
video_1080_10s_30MB_h265.mp4
```

c. During testing, you can open another terminal and enter the following command.
If you can see that VPU Utilization is in use and is calling the HEVC decoder , it
means that the HEVC hardware decoding is working properly.

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 21.71%
17:37:33 09:37:32 ~ 09:37:33 [ffff5ff70dd50138] P2 HEVC decoder 1920x1080 215
frames, current fps 30.39, average fps 32.01
```


9) The method for testing VP9 hardware decoding video using MPV is as follows:
a. Navigate to the directory containing the test videos.

```console
orangepi@orangepi:~$ cd test_videos
```

b. Use the following command to play videos in VP9 format.
a) Debian12

```console
orangepi@orangepi:~/test_videos$ mpv --hwdec=yes video_1080_10s_30MB_vp9.webm
```

b) Ubuntu24.04

```console
orangepi@orangepi:~/test_videos$ mpv --hwdec=auto video_1080_10s_30MB_vp9.webm
```

c. During testing, you can open another terminal and enter the following command.
If you can see that VPU Utilization is in use and is calling VP9 decoder , it
means that VP9 hardware decoding can be used normally.

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 12.00%
17:37:43 09:37:43 ~ 09:37:43 [ffff5ff70d284138] P2 VP9 decoder 1920x1080 213
frames, current fps 30.92, average fps 32.36
```


10) The method for testing VP8 hardware decoding video using MPV is as follows:
a. Navigate to the directory containing the test videos.

```console
orangepi@orangepi:~$ cd test_videos
```

b. Use the following command to play videos in VP8 format.
a) Debian12

```console
orangepi@orangepi:~/test_videos$ mpv --hwdec=yes video_1080_10s_30MB_vp8.webm
```

b) Ubuntu24.04

```console
orangepi@orangepi:~/test_videos$ mpv --hwdec=auto video_1080_10s_30MB_vp8.webm
```

c. During testing, you can open another terminal and enter the following command.
If you can see that VPU Utilization is in use and is calling VP8 decoder , it
means that VP8 hardware decoding can be used normally.

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 11.23%
17:37:53 09:37:53 ~ 09:37:53 [ffff5ff637b08138] P2 VP8 decoder 1920x1080 210
frames, current fps 28.87, average fps 29.65
```


11) After adding the hwdec configuration in ~/.config/mpv/mpv.conf , using commands
to play videos without adding the --hwdec parameter will also use hardware decoding by
default. In addition, playing videos directly using the MPV player on the desktop will
also use hardware decoding by default. The specific commands are as follows:
a. Debian12 ：

```console
orangepi@orangepi:~$ echo "hwdec=yes" > ~/.config/mpv/mpv.conf
```

b. Ubuntu24.04 ：

```console
orangepi@orangepi:~$ echo "hwdec=auto" > ~/.config/mpv/mpv.conf
```

