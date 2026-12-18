# 3.26. Testing Methods for FFmpeg Video Hardware Decoding


1) The supported hardware decoding formats are as follows:
a. Video hardware decoding - AV1
b. Video hardware decoding - H.263
c. Video hardware decoding - H.264
d. Video hardware decoding - HEVC
e. Video hardware decoding - MPEG-2
f. Video hardware decoding - MPEG-4
g. Video hardware decoding - VP8
h. Video hardware decoding - VP9

2) The test video collection is named test_videos.tar.gz, which can be downloaded from
the official tool on the development board's download page . After downloading, upload
it to the HOME directory of the Linux system and then decompress it.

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


3) The test videos corresponding to AV1, H.264, HEVC, and VP9 are as follows:
Video Format Corresponding test video file
AV1 Big_Buck_Bunny_1080_10s_30MB_av1.mp4
H.264 Big_Buck_Bunny_1080_10s_30MB_h264.mp4
HEVC video_1080_10s_30MB_h265.mp4
VP9 video_1080_10s_30MB_vp9.webm
VP8 video_1080_10s_30MB_vp8.webm
MPEG-4 video_1080p_30fps_MPEG-4.avi
MPEG-2 video_1080p_30fps_MPEG-2.mpg
H.263 Big_Buck_Bunny_h263.3gp

4) The FFmpeg method for testing AV1 hard decoding video is as follows ：
a. Enter the test video directory

```console
orangepi@orangepi:~$ cd test_videos
```

b. Use the following command to play AV1 format video.

```console
orangepi@orangepi:~/test_videos$ ffplay -vcodec av1_v4l2m2m \
Big_Buck_Bunny_1080_10s_30MB_av1.mp4
```

c. When testing, open another terminal and enter the following command. If you
can see VPU Utilization is in use and the AV1 decoder is called, it means that
AV1 hardware decoding is working properly.

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 27.02%
17:45:13 09:45:11 ~ 09:45:12 [ffff000142d88138] AV1 decoder 1920x1080 271 frames,
current fps 29.71, average fps 51.35
```


5) The method for testing H264 hardware decoding video using FFmpeg is as follows:
a. Navigate to the directory containing the test videos.

```console
orangepi@orangepi:~$ cd test_videos
```

b. Use the following command to play H264 format video.

```console
orangepi@orangepi:~/test_videos$ ffplay -vcodec h264_v4l2m2m \
Big_Buck_Bunny_1080_10s_30MB_h264.mp4
```

c. During testing, open another terminal and enter the following command. If you
can see VPU Utilization is in use and the H264 decoder is called, it means that
the H264 hardware decoding is working properly.

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 27.02%
17:38:33 09:38:29 ~ 09:38:32 [ffff000157ac0138] H.264 decoder 1920x1080 300 frames,
current fps 29.41, average fps 30.19
```


6) The FFmpeg method for testing HEVC hard decoding video is as follows ：
a. Enter the directory of the test video.

```console
orangepi@orangepi:~$ cd test_videos
```

b. Use the following command to play HEVC format video.

```console
orangepi@orangepi:~/test_videos$ ffplay -vcodec hevc_v4l2m2m \
video_1080_10s_30MB_h265.mp4
```

c. During testing, open another terminal and enter the following command. If you
can see that VPU Utilization is in use and the HEVC decoder is called, it means
that HEVC hardware decoding is working properly.

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 14.30%
17:43:19 09:43:19 ~ 09:43:19 [ffff000159e20138] HEVC decoder 1920x1080 201
frames, current fps 25.43, average fps 339.90
```


7) The FFmpeg method for testing VP9 hard decoding video is as follows ：
a. Enter the directory of the test video.

```console
orangepi@orangepi:~$ cd test_videos
```

b. Use the following command to play the VP9 format video.

```console
orangepi@orangepi:~/test_videos$ ffplay -vcodec vp9_v4l2m2m \
video_1080_10s_30MB_vp9.webm
```

c. During testing, open another terminal and enter the following command. If you
can see VPU Utilization is in use and the VP9 decoder is called, it means that
VP9 hardware decoding is working properly.

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 11.23%
17:47:38 09:47:38 ~ 09:47:38 [ffff00011d250138] VP9 decoder 1920x1080 213 frames,
current fps 22.37, average fps 288.94
```


8) The FFmpeg method for testing VP8 hard decoding video is as follows ：
a. Enter the directory of the test video.

```console
orangepi@orangepi:~$ cd test_videos
```

b. Use the following command to play the VP8 format video.

```console
orangepi@orangepi:~/test_videos$ ffplay -vcodec vp8_v4l2m2m \
video_1080_10s_30MB_vp8.webm
```

c. During testing, open another terminal and enter the following command. If you
can see VPU Utilization is in use and the VP8 decoder is called, it means that
VP8 hardware decoding is working properly.

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 11.23%
17:47:38 09:47:38 ~ 09:47:38 [ffff00011d250138] VP8 decoder 1920x1080 213 frames,
current fps 22.37, average fps 288.94
```


9) The FFmpeg method for testing MPEG-2 hard decoding video is as follows ：
a. Enter the directory of the test video.

```console
orangepi@orangepi:~$ cd test_videos
```

b. Use the following command to play the video in MPEG-2 format.

```console
orangepi@orangepi:~/test_videos$ ffplay -vcodec mpeg2_v4l2m2m \
video_1080p_30fps_MPEG-2.mpg
```

c. During testing, open another terminal and enter the following command. If you
can see VPU Utilization is in use and the MPEG-2 decoder is called, it means
that the MPEG-2 hardware decoding is working properly.

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 14.50%
11:57:41 03:57:39 ~ 03:57:41 [ffff0000e17b8138] MPEG-2 ES decoder 1920x1080 252
frames, current fps 29.55, average fps 45.19
```


10) The FFmpeg method for testing MPEG-4 hard decoding video is as follows ：
a. Enter the directory of the test video.

```console
orangepi@orangepi:~$ cd test_videos
```

b. Use the following command to play the video in MPEG-4 format.

```console
orangepi@orangepi:~/test_videos$ ffplay -vcodec mpeg4_v4l2m2m \
video_1080p_30fps_MPEG-4.avi
```

c. During testing, open another terminal and enter the following command. If you
can see VPU Utilization is in use and the MPEG-4 decoder is called, it means
that the MPEG-4 hardware decoding is working properly.

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 100.00%
11:56:19 03:56:18 ~ 03:56:19 [ffff00018a640138] MPEG-4 part 2 ES decoder
1920x1080 242 frames, current fps 35.98, average fps 36.26
```


11) The FFmpeg method for testing H.263 hard decoding video is as follows ：
a. Enter the directory of the test video.

```console
orangepi@orangepi:~$ cd test_videos
```

b. Use the following command to play H.263 format video.

```console
orangepi@orangepi:~/test_videos$ ffplay -vcodec h263_v4l2m2m \
Big_Buck_Bunny_h263.3gp
```

c. During testing, open another terminal and enter the following command. If you
can see VPU Utilization is in use and the H.263 decoder is called, it means that
the H.263 hardware decoding is working properly.

```console
orangepi@orangepi:~$ sudo vpu_test.sh
VPU Utilization: 5.02%
11:53:24 03:53:23 ~ 03:53:24 [ffff0001c6ce0138] H.263 decoder 352x288 231 frames,
current fps 27.20, average fps 32.09
```

