# 3.24. Testing Methods for Video Players and Gstreamer Video

Hardware Decoding

1) The supported hardware decoding formats are as follows ：
a. Video hardware decoding - AV1
b. Video hardware decoding - H.264
c. Video hardware decoding - HEVC
d. Video hardware decoding - VP9
e. Video hardware decoding - VP8
f. Video hardware decoding - MPEG-4
g. Video hardware decoding - MPEG-2
h. Video hardware decoding - H.263
2) The test video collection is test_videos.tar.gz, which can be downloaded from the
official tool on the development board's data download page . After downloading,
upload it to the HOME directory of the Linux system and then decompress it.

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


3) Add the test video file to the Videos player.
a. Open the Videos player on the desktop.


![p184](img/p184-2.jpg)


b. Then click the + sign in the upper left corner of the Videos folder and use the
Add Local Video button to add all the test video files in the test_videos folder to
the Videos folder.


![p185](img/p185-2.jpg)



![p185](img/p185-3.jpg)


c. The test video is displayed as follows after it is imported into the player:


![p185](img/p185-4.jpg)


4) The test methods for AV1, H.264, HEVC, VP9, VP8, MPEG-4, MPEG-2, and H.263
are similar. AV1 video is used as an example for the test method.
a. The test videos for AV1, H.264, HEVC, VP9, VP8, MPEG-4, MPEG-2, and
H.263 are as follows:
Video Format Corresponding test video file
AV1 Big_Buck_Bunny_1080_10s_30MB_av1.mp4
H.264 Big_Buck_Bunny_1080_10s_30MB_h264.mp4
HEVC video_1080_10s_30MB_h265.mp4
VP9 video_1080_10s_30MB_vp9.webm
VP8 video_1080_10s_30MB_vp8.webm
MPEG-4 video_1080p_30fps_MPEG-4.avi
MPEG-2 video_1080p_30fps_MPEG-2.mpg
H.263 Big_Buck_Bunny_h263.3gp
b. Double-click to open the AV1 video file.


![p186](img/p186-2.jpg)


c. You can select loop play in the lower right corner of the player.


![p186](img/p186-3.jpg)


d. Then open another terminal and enter the following command. If you can see
VPU Utilization is in use and the AV1 decoder is called, AV1 hardware
decoding is working properly.

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 7.47%
11:14:04 13:14:00 ~ 13:14:04 [ffff0000f1ec0138] AV1 decoder 1920x1080 334 frames,
current fps 29.76, average fps 30.19
```


5) The commands for testing hardware-decoded video using Gstreamer are as follows.
The test methods for AV1, H.264, HEVC, VP9, VP8, MPEG-4, MPEG-2, and H.263 are
similar. AV1 video is used as an example here.
Please perform the following test under the orangepi user, do not switch to the
root user.
a. Use playbin to play audio and video files directly. The specific commands are as
follows ：

```console
orangepi@orangepi:~$ gst-launch-1.0 playbin \
uri=file:///home/orangepi/test_videos/Big_Buck_Bunny_1080_10s_30MB_av1.mp4
```

b. Use playbin and specify the video sink link (displayed via gtkglsink)

```console
orangepi@orangepi:~$ gst-launch-1.0 playbin \
uri=file:///home/orangepi/test_videos/Big_Buck_Bunny_1080_10s_30MB_av1.mp4 \
video-sink="glupload ! glcolorconvert ! glcolorbalance ! gtkglsink"
```

c. Use decodebin to decode the video and display it.

```console
orangepi@orangepi:~$ gst-launch-1.0 filesrc \
location=/home/orangepi/test_videos/Big_Buck_Bunny_1080_10s_30MB_av1.mp4 ! \
decodebin ! glupload ! glcolorconvert ! glcolorbalance ! gtkglsink
```

d. Use decodebin to only decode the video and output it in NV12 format without
displaying it.

```console
orangepi@orangepi:~$ gst-launch-1.0 filesrc \
location=/home/orangepi/test_videos/Big_Buck_Bunny_1080_10s_30MB_av1.mp4 ! decodebin ! \
video/x-raw,format=NV12 ! fakesink sync=true
```

e. When testing, open another terminal and enter the following command. If you
can see VPU Utilization in use and the AV1 decoder is called, it means that AV1
hardware decoding is working properly.

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 7.47%
11:14:04 13:14:00 ~ 13:14:04 [ffff0000f1ec0138] AV1 decoder 1920x1080 334 frames,
current fps 29.76, average fps 30.19
```

