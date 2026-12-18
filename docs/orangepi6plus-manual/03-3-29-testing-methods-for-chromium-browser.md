# 3.29. Testing Methods for Chromium Browser

Hardware-Decoded Video Playback

1) Open the Chromium browser.


![p205](img/p205-2.jpg)


2) Then enter chrome://gpu in the Chromium browser to check the support of GPU and
video decoding.


![p206](img/p206-2.jpg)


3) Then you can open the video website in the browser to play a video file, or enter the
following path name in the browser to play a test video file that comes with the system.
/opt/video_h265.mp4


![p206](img/p206-3.jpg)


4) When playing a video, you can run the vpu_test.sh script in the terminal. If you see
the printout on the right side of the figure below, it means that the hardware is being used
to decode the video.

```console
orangepi@orangepi:~$ vpu_test.sh
```



![p207](img/p207-2.jpg)

