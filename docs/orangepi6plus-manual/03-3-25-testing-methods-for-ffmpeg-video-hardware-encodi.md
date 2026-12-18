# 3.25. Testing Methods for FFmpeg Video Hardware Encoding


1) The supported video hardware encoding formats are as follows ：
a. H.264 video hardware encoding
b. HEVC video hardware encoding
c. VP8 video hardware encoding
d. MJPEG video hardware encoding

2) Prepare a video encoding test file. For example, you can decode the file
big_buck_bunny_1080p_h264.mov to obtain an NV12 format YUV file
big_buck_bunny_1080p.nv12.
a. Download the video big_buck_bunny_1080p_h264.mo.

```console
orangepi@orangepi:~$ wget \
https://download.blender.org/peach/bigbuckbunny_movies/big_buck_bunny_1080p_h264.mov
```

b. Then obtain the first 60 seconds of the video file
big_buck_bunny_1080p_h264.mov to save space.

```console
orangepi@orangepi:~$ ffmpeg -i big_buck_bunny_1080p_h264.mov -t 60 -c copy \
output_first_1min.mov
```

c. Then decode the output_first_1min.mov file to obtain the YUV file
big_buck_bunny_1080p.yuv in NV12 format.

```console
orangepi@orangepi:~$ ffmpeg -c:v h264_v4l2m2m -i output_first_1min.mov -pix_fmt nv12 \
big_buck_bunny_1080p.yuv
```

d. The decoded YUV file is shown below. ：

```console
orangepi@orangepi:~$ ls big_buck_bunny_1080p.yuv -lh
-rw-r--r-- 1 orangepi orangepi 4.2G Sep 28 17:56 big_buck_bunny_1080p.yuv
```


3) The test method for H.264 video hardware encoding is as follows ：
a. Execute the following command to test the H.264 encoding function.

```console
orangepi@orangepi:~$ ffmpeg -f rawvideo -pix_fmt nv12 -r 60 -video_size \
1920x1080 -i big_buck_bunny_1080p.yuv -c:v h264_v4l2m2m bbb_1080p_h264.mp4
```

b. During the test, you can open another terminal and enter the following command.
If you can see that VPU Utilization is in use and H.264 encoder is being called,
it means that the H.264 hardware encoding test is successful.

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 97.45%
17:55:41 09:55:38 ~ 09:55:41 [ffff5ff732138138] P2 H.264 encoder 1920x1080 1262
frames, current fps 534.04, average fps 500.48
```

c. The file generated after encoding is as follows ：

```console
orangepi@orangepi:~$ ls bbb_1080p_h264.mp4 -lh
-rw-r--r-- 1 orangepi orangepi 1.3M Oct 23 17:57 bbb_1080p_h264.mp4
```


4) The test method for HEVC video hardware encoding is as follows ：
a. Run the following command to test the HEVC encoding function.

```console
orangepi@orangepi:~$ ffmpeg -f rawvideo -pix_fmt nv12 -r 60 -video_size \
1920x1080 -i big_buck_bunny_1080p.yuv -c:v hevc_v4l2m2m bbb_1080p_hevc.mp4
```

b. During the test, you can open another terminal and enter the following command.
If you can see that VPU Utilization is in use and HEVC encoder is being called,
it means that the HEVC hardware encoding test is successful.

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 100.00%
17:59:45 09:59:43 ~ 09:59:45 [ffff5ff5e86a4138] P2 HEVC encoder 1920x1080 1398
frames, current fps 508.94, average fps 485.86
```

c. The generated file after encoding is shown below:

```console
orangepi@orangepi:~$ ls bbb_1080p_hevc.mp4 -lh
-rw-r--r-- 1 orangepi orangepi 646K Oct 23 17:59 bbb_1080p_hevc.mp4
```


5) The test method for VP8 video hardware encoding is as follows:
a. Execute the following command to test the VP8 encoding function.

```console
orangepi@orangepi:~$ ffmpeg -f rawvideo -pix_fmt nv12 -r 60 -video_size \
1920x1080 -i big_buck_bunny_1080p.yuv -c:v vp8_v4l2m2m \
bbb_1080p_vp8.webm
```

b. During the test, you can open another terminal and enter the following command.
If you can see that VPU Utilization is in use and VP8 encoder is being called, it
means that the VP8 hardware encoding test is successful.

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 94.41%
18:07:31 10:07:28 ~ 10:07:31 [ffff5ff60f6dc138] P2 VP8 encoder 1920x1080 1414
frames, current fps 475.36, average fps 475.47
```

c. The generated file after encoding is shown below:

```console
orangepi@orangepi:~$ ls bbb_1080p_vp8.webm -lh
-rw-r--r-- 1 orangepi orangepi 5.8M Oct 23 18:07 bbb_1080p_vp8.webm
```


6) The test method for MJPEG video hardware encoding is as follows:
a. Execute the following command to test the MJPEG encoding function.

```console
orangepi@orangepi:~$ ffmpeg -f rawvideo -pix_fmt nv12 -r 60 -video_size \
1920x1080 -i big_buck_bunny_1080p.yuv -c:v mjpeg_v4l2m2m \
bbb_1080p_mjpeg.avi
```

b. During the test, you can open another terminal and enter the following command.
If you can see that VPU Utilization is in use and MJPEG encoder is being
called, it means that the MJPEG hardware encoding test is successful.

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 48.70%
18:13:35 10:13:34 ~ 10:13:35 [ffff5ff72cc4c138] P2 MJPEG encoder 1920x1080 1280
frames, current fps 826.51, average fps 786.07
```

c. The generated file after encoding is shown below:

```console
orangepi@orangepi:~$ ls bbb_1080p_mjpeg.avi -lh
-rw-r--r-- 1 orangepi orangepi 302M Oct 23 18:13 bbb_1080p_mjpeg.avi
```

