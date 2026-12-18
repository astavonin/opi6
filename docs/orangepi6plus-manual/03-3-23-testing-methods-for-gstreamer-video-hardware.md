# 3.23. Testing Methods for Gstreamer Video Hardware

Encoding

1) The supported video hardware encoding formats are as follows ：
a. H.264 video hardware encoding
b. HEVC video hardware encoding
c. VP8 video hardware encoding
d. VP9 video hardware encoding

2) Prepare a video encoding test file. For example, you can decode the
big_buck_bunny_1080p_h264.mov file to obtain the NV12 format YUV file
big_buck_bunny_1080p.nv12.
a. Download the big_buck_bunny_1080p_h264.mo video.

```console
orangepi@orangepi:~$ wget \
https://download.blender.org/peach/bigbuckbunny_movies/big_buck_bunny_1080p_h264.mov
```

b. Then obtain the first 60 seconds of the big_buck_bunny_1080p_h264.mov video
file to save space.

```console
orangepi@orangepi:~$ ffmpeg -i big_buck_bunny_1080p_h264.mov -t 60 -c copy \
output_first_1min.mov
```

c. Then decode the output_first_1min.mov file to obtain the NV12-formatted YUV
file big_buck_bunny_1080p.nv12.

```console
orangepi@orangepi:~$ gst-launch-1.0 filesrc \
location=output_first_1min.mov ! \
decodebin ! video/x-raw,format=NV12 ! filesink location=big_buck_bunny_1080p.nv12
```

d. The decoded YUV file is as follows:

```console
orangepi@orangepi:~$ ls big_buck_bunny_1080p.nv12 -lh
-rw-r--r-- 1 orangepi orangepi 4.2G Sep 2 9:50 big_buck_bunny_1080p.nv12
```


3) The test method for H.264 video hardware encoding is as follows: ：
a. Execute the following command to test the H.264 encoding function.

```console
orangepi@orangepi:~$ gst-launch-1.0 filesrc \
location=big_buck_bunny_1080p.nv12 ! videoparse width=1920 height=1080 \
framerate=30/1 format=i420 ! video/x-raw,colorimetry=bt709 ! v4l2h264enc \
capture-io-mode=mmap output-io-mode=dmabuf \
extra-controls="encode,fixed_qp=28" ! video/x-h264,profile=main,level=\(string\)5 ! \
filesink location=big_buck_bunny_1080p.h264
```

b. During the test, open another terminal and enter the following command. If you
can see that VPU Utilization is in use and the H.264 encoder is called, the
H.264 hardware encoding test is successful.

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 100.00%
10:34:20 12:34:18 ~ 12:34:20 [ffff0000beb28138] H.264 encoder 1920x1080 1058
frames, current fps 598.28, average fps 551.07
```

c. The file generated after encoding is as follows ：

```console
orangepi@orangepi:~$ ls big_buck_bunny_1080p.h264 -lh
-rw-r--r-- 1 orangepi orangepi 57M Sep 2 10:23 big_buck_bunny_1080p.h264
```

4) The test method for HEVC video hardware encoding is as follows ：
a. Run the following command to test the HEVC encoding function.

```console
orangepi@orangepi:~$ gst-launch-1.0 filesrc \
location=big_buck_bunny_1080p.nv12 ! \
videoparse width=1920 height=1080 framerate=30/1 format=i420 ! \
video/x-raw,colorimetry=bt709 ! \
v4l2h265enc capture-io-mode=mmap output-io-mode=dmabuf \
extra-controls="encode,fixed_qp=28" ! \
video/x-h265,profile=main,level=\(string\)5 ! \
filesink location=big_buck_bunny_1080p.hevc
```

b. During the test, open another terminal and enter the following command. If you
can see that VPU Utilization is in use and the HEVC encoder is called, the
HEVC hardware encoding test is successful.

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 100.00%
10:33:00 12:32:58 ~ 12:33:00 [ffff00009c938138] HEVC encoder 1920x1080 1094
frames, current fps 543.69, average fps 508.90
```

c. The file generated after encoding is as follows ：

```console
orangepi@orangepi:~$ ls big_buck_bunny_1080p.hevc -lh
-rw-r--r-- 1 orangepi orangepi 53M Sep 2 20:34 big_buck_bunny_1080p.hevc
```


5) The test method for VP8 video hardware encoding is as follows ：
a. Run the following command to test the VP8 encoding function.

```console
orangepi@orangepi:~$ gst-launch-1.0 filesrc \
location=big_buck_bunny_1080p.nv12 ! \
videoparse width=1920 height=1080 framerate=30/1 format=i420 ! \
video/x-raw,colorimetry=bt709 ! v4l2vp8enc ! webmmux ! \
filesink location=big_buck_bunny_1080p.vp8
```

b. During the test, open another terminal and enter the following command. If you
can see that VPU Utilization is in use and the VP8 encoder is called, the HEVC
hardware encoding test is successful.

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 94.41%
10:38:25 12:38:23 ~ 12:38:25 [ffff0001907dc138] VP8 encoder 1920x1080 1294 frames,
current fps 554.46, average fps 525.38
```

c. The file generated after encoding is as follows ：

```console
orangepi@orangepi:~$ ls big_buck_bunny_1080p.vp8 -lh
-rw-r--r-- 1 orangepi orangepi 197M Sep 2 10:38 big_buck_bunny_1080p.vp8
```


6) The test method for VP9 video hardware encoding is as follows ：
a. Run the following command to test the VP9 encoding function.

```console
orangepi@orangepi:~$ gst-launch-1.0 filesrc \
location=big_buck_bunny_1080p.nv12 ! \
videoparse width=1920 height=1080 framerate=30/1 format=i420 ! \
video/x-raw,colorimetry=bt709 ! v4l2vp9enc ! webmmux ! \
filesink location=big_buck_bunny_1080p.vp9
```

b. During the test, open another terminal and enter the following command. If you
can see that VPU Utilization is in use and the VP9 encoder is called, the HEVC
hardware encoding test is successful.

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 100.00%
20:40:08 12:40:06 ~ 12:40:08 [ffff0001b2ff4138] VP9 encoder 1920x1080 1417 frames,
current fps 582.47, average fps 526.19
```

c. The file generated after encoding is as follows:

```console
orangepi@orangepi:~$ ls big_buck_bunny_1080p.vp9 -lh
-rw-r--r-- 1 orangepi orangepi 152M Sep 2 10:40 big_buck_bunny_1080p.vp9
```

