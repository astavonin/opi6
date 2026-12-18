# 3.44. Usage of CIX AI Model Hub


### 3.44.1. Method for downloading CIX AI Model Hub

The CIX AI Model Hub provides a range of cutting-edge machine learning
models optimized for device deployment, including numerous pre optimized and out
of the box AI models. Through this model library, we can easily deploy AI models to
the Orange Pi 6 Plus development board.

3.44.1.1. Method of downloading through the modelscope
command line

1) The warehouse address is as follows:
https://www.modelscope.cn/models/cix/ai_model_hub_25_Q3


![p271](img/p271-2.jpg)


2) Before downloading, please install ModelScope using the following command.
a. The commands in Debian12 and Ubuntu24.04 are as follows:

```console
orangepi@orangepi:~$ sudo apt-get install -y python3-pip
orangepi@orangepi:~$ pip3 install modelscope --break-system-packages \
-i https://repo.huaweicloud.com/repository/pypi/simple \
--trusted-host repo.huaweicloud.com
```

b. The commands in Ubuntu22.04 are as follows:

```console
orangepi@orangepi:~$ sudo apt-get install -y python3-pip
orangepi@orangepi:~$ pip3 install modelscope \
-i https://repo.huaweicloud.com/repository/pypi/simple \
--trusted-host repo.huaweicloud.com
```


3) Then set the environment variables.

```console
orangepi@orangepi:~$ export PATH="$HOME/.local/bin:$PATH"
```


4) The following command can download the complete model library. The --local_dir
parameter will download the model library to /home/orangepi/ai_model_hub_25_Q3 ,
which can be modified according to your own needs.
After downloading ai_comoded_hub_25_Q3, it requires approximately 60 GB of
storage space. Please ensure that the system has sufficient available space.

```console
orangepi@orangepi:~$ modelscope download --model cix/ai_model_hub_25_Q3 \
--local_dir '/home/orangepi/ai_model_hub_25_Q3'
```



![p272](img/p272-2.jpg)


5) The downloaded model library is shown below:

```console
orangepi@orangepi:~$ ls ai_model_hub_25_Q3
configuration.json datasets demos EULA.md LICENSE models README.md
ReleaseNote.md requirements.txt scripts utils
```


3.44.1.2. Method of downloading through Git

1) The warehouse address is as follows:
https://www.modelscope.cn/models/cix/ai_model_hub_25_Q3


![p272](img/p272-3.jpg)


2) Install git lfs.

```console
orangepi@orangepi:~$ sudo apt-get install -y git-lfs
```

3) Then use the following command to download ai_model_hub .

```console
orangepi@orangepi:~$ git clone \
https://www.modelscope.cn/cix/ai_model_hub_25_Q3.git
```


After downloading ai_comoded_hub_25_Q3, it requires approximately 120 GB
of storage space. Please ensure that the system has sufficient available space.

4) The downloaded model library is shown below:

```console
orangepi@orangepi:~$ ls ai_model_hub_25_Q3
configuration.json datasets demos EULA.md LICENSE models README.md
ReleaseNote.md requirements.txt scripts utils
```


### 3.44.2. Installing Dependency Packages for NPU

Before testing the model, please follow the steps below to install the dependency
package, otherwise the test will report an error.

It is recommended to use Anaconda to create a virtual environment for Python
3.11 on the Ubuntu 24.04 system first, and then install the NPU dependency package,
otherwise some models may not work. Please refer to the instructions in the section
on Installing Anaconda for the steps to install Anaconda.

1) To install Python dependency packages, the command is as follows:

```console
orangepi@orangepi:~$ sudo apt-get install -y cmake
orangepi@orangepi:~$ cd ai_model_hub_25_Q3
orangepi@orangepi:~/ai_model_hub_25_Q3$ pip3 install -r requirements.txt \
--break-system-packages -i https://repo.huaweicloud.com/repository/pypi/simple \
--trusted-host repo.huaweicloud.com
```


2) Ensure that the aipu.ko kernel module has been loaded properly and that there are aipu
device nodes under /dev/ .

```console
orangepi@orangepi:~$ lsmod | grep aipu
aipu 98304 0
orangepi@orangepi:~$ ls /dev/aipu
/dev/aipu
```

3) Ensure that libnoe and ZhouyiOperators-x2 are installed.

```console
orangepi@orangepi:~$ pip3 list | grep libnoe
libnoe 2.0.1
orangepi@orangepi:~$ pip3 list | grep Zhouyi
ZhouyiOperators-x2 25.4.23
```


libnoe and ZhouyiOperators-x2 are installed by default on Linux systems, but if
you create a new Python environment using Anaconda, you need to reinstall them.
The specific command is as follows:

```console
$ pip3 install \
/usr/share/cix/pypi/ZhouyiOperators_x2-25.4.23-py3-none-any.whl \
--break-system-packages --force-reinstall \
-i https://repo.huaweicloud.com/repository/pypi/simple \
--trusted-host repo.huaweicloud.com
$ pip3 install \
/usr/share/cix/pypi/libnoe-2.0.1-py3-none-manylinux2014_aarch64.whl \
--break-system-packages --force-reinstall \
-i https://repo.huaweicloud.com/repository/pypi/simple \
--trusted-host repo.huaweicloud.com
```


4) Ensure that the version of cix-neo-umd is 2.0.2 or above.

```console
orangepi@orangepi:~$ dpkg -l | grep cix-noe-umd
ii cix-noe-umd 2.0.2 arm64 cix-noe-umd package
```


If the cix-neo-umd version is lower than 2.0.2, please download and use the
latest version of the Linux image for the next testing.

### 3.44.3. Method for installing onnxrruntime_zhouyi

The onnxrruntime_zhouyi package is only used by some models. If there is no
indication, this package does not need to be installed for now.

Ubuntu24.04 requires the use of Anaconda to create a virtual environment for
Python3.11 in order to install onnxruntime_zhouyi properly. Please refer to the
instructions in the "Installing Anaconda Methods" section for the steps to install
Anaconda.

1) Ensure that the version of the cix-npu-onnxruntime package is 1.1.0 or higher.

```console
orangepi@orangepi:~$ dpkg -l | grep cix-npu-onnxruntime
ii cix-npu-onnxruntime 1.1.0 arm64 cix-npu-onnxruntime package
```


If the cix-npu-onnxruntime version is less than 1.1.0, please download and use
the latest version of the Linux image before proceeding with the next testing.

2) Uninstall the onnxrruntime package. This package and onnxrruntime_zhouyi can only
be chosen from two options and cannot be installed simultaneously.

```console
orangepi@orangepi:~$ pip3 uninstall -y onnxruntime --break-system-packages
```


3) Install onnxruntime_zhouyi with the following command:

```console
orangepi@orangepi:~$ pip3 install \
/usr/share/cix/pypi/onnxruntime_zhouyi-1.20.0-cp311-cp311-linux_aarch64.whl \
--break-system-packages --force-reinstall \
-i https://repo.huaweicloud.com/repository/pypi/simple \
--trusted-host repo.huaweicloud.com
```


4) After installation, please make sure that the corresponding package version is the
same as the one below.

```console
orangepi@orangepi:~$ pip3 list | grep Zhouyi
ZhouyiOperators-x2 25.4.23
orangepi@orangepi:~$ pip3 list | grep onnxruntime-zhouyi
onnxruntime-zhouyi 1.20.0
orangepi@orangepi:~$ dpkg -l | grep cix-noe-umd
ii cix-noe-umd 2.0.2 arm64 cix-noe-umd package
orangepi@orangepi:~$ pip3 list | grep libnoe
libnoe 2.0.1
```


### 3.44.4. List of Tested Models

Model Name CPU NPU
inference reasoning
Audio/Speech_Recognotion
onnx_whisper_medium_multilingual OK OK
onnx_whisper_small_multi_language OK OK
onnx_whisper_tiny_multi_language OK OK
ComputeVision/BEV
onnx_BEV_RoadSeg OK OK
ComputeVision/Body_Analysis
onnx_age_googlenet OK OK
onnx_gender_googlenet OK OK
ComputeVision/Depth_Estimation
onnx_depth_anything_v2 OK OK
onnx_fsre_depth OK OK
onnx_MiDaS_v2 OK OK
ComputeVision/Face_Detection
onnx_centerface OK OK
onnx_facenet OK OK
onnx_rfb_320 OK OK
ComputeVision/Face_Recognition
onnx_scrfd_arcface OK OK
ComputeVision/Image_Classification
onnx_inception_v3 OK OK
onnx_mobilenet_v2 OK OK
onnx_mobilenet_v2_12_int8 OK OK
onnx_mobilenet_v2_12_qdq OK OK
onnx_resnet_v1_101 OK OK
onnx_resnet_v1_12_int8 OK OK
onnx_resnet_v1_12_qdq OK OK
onnx_resnet_v1_50 OK OK
onnx_vgg_16 OK OK
onnx_vgg16_12_int8 OK OK
onnx_vgg16_12_qdq OK OK
onnx_vit-base-16-224 OK OK
ComputeVision/Image_Enhancement
onnx_AGLLNet OK OK
onnx_nighttime_dehaze OK OK
onnx_pairlie OK OK
ComputeVision/Lane_Detection
onnx_lanenet OK OK
onnx_LSTR OK OK
onnx_Ultra_Fast_Lane_Detection OK OK
onnx_Ultra_Fast_Lane_Detection_v2 OK OK
ComputeVision/Object_Detection
onnx_resnet50_ssd300 OK OK
onnx_retinanet OK OK
onnx_vehicle_detection OK OK
onnx_yolov12_m OK OK
onnx_yolov12_n OK OK
onnx_yolo_v3 OK OK
onnx_yolov8_l OK OK
onnx_yolov8l_worldv2 OK OK
onnx_yolov8_n OK OK
onnx_yolox_l OK OK
onnx_yolox_m OK OK
onnx_yolox_s OK OK
torch_centernet_resnet50 OK OK
ComputeVision/OCR
onnx_crnn OK OK
onnx_PP_OCRv4 OK OK
ComputeVision/Pose_Estimation
onnx_handpose OK OK
onnx_hrnet_pose OK OK
onnx_openpose OK OK
onnx_yolov8s_pose OK OK
ComputeVision/Semantic_Segmentation
onnx_BiSeNet OK OK
onnx_deeplab_v3 OK OK
onnx_deeplabv3_plus OK OK
onnx_duc OK OK
onnx_fcn_resnet50 OK OK
onnx_pphumanseg OK OK
onnx_road_segmentation OK OK
onnx_sam2_1_tiny OK OK
onnx_u2net OK OK
onnx_yolov8_segmentation OK OK
torch_fast_scnn OK OK
ComputeVision/Super_Resolution
onnx_real_esrgan OK OK
onnx_super_resolution OK OK
onnx_vdsr OK OK

### 3.44.5. Testing Method for Speech_Secognotion Class Models in Audio

Before testing the model, please install the dependency packages according to
the instructions in the section on installing NPU dependencies , otherwise the test will
report errors.

3.44.5.1. onnx_whisper_medium_multilingual Case

The onnx_whisper_medium_multilingual speech recognition case is used to convert
audio files into text. The testing steps are as follows:

1) Go to the onnx_hisper_cedium_maultilingual directory.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/Audio/Speech_Recognotion/onnx_whisper_medium_multilingual
```


2) The command to use CPU for inference is as follows:
orangepi@orangepi:~/ai_model_hub_25_Q3/models/Audio/Speech_Recognotion/onnx_whisper_medi
um_multilingual$ python3 inference_onnx.py

3) After the CPU completes the inference, a test_oudio_onnx.txt file will be generated
under the output, which contains the result of converting test_data/test_oudio.flac to text.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/Audio/Speech_Recognotion/onnx_whisper_medi
um_multilingual$ cat output/test_audio_onnx.txt
They regain their apartment, apparently without disturbing the household of Gainwell.

4) The command to use NPU for inference is as follows:
orangepi@orangepi:~/ai_model_hub_25_Q3/models/Audio/Speech_Recognotion/onnx_whisper_medi
um_multilingual$ python3 inference_npu.py --backend npu \
--encoder_model_path whisper_medium_multilingual_encoder.cix \
--decoder_model_path whisper_medium_multilingual_decoder.cix
......
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 5.
Output tensor count is 2.
npu: noe_create_job success
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success

5) After the NPU inference is completed, a test_oudio_npu.exe file will be generated
under the output, which contains the result of converting test_data/test_oudio.flac to text.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/Audio/Speech_Recognotion/onnx_whisper_medi
um_multilingual$ cat output/test_audio_npu.txt
They regain their apartment, apparently without disturbing the household of Gainwell.

3.44.5.2. onnx_whisper_small_multi_language Case

The onnx_whisper_small_multi_language speech recognition case is used to convert
audio files into text. The testing steps are as follows:

1) Go to the onnx_hisper_stmall_rulti_1anguage directory.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/Audio/Speech_Recognotion/onnx_whisper_small_multi_language
```


2) The command to use CPU for inference is as follows, which by default converts
test_data/2.wav audio to text.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/Audio/Speech_Recognotion/onnx_whisper_smal
l_multi_language$ python3 inference_onnx.py
......
[[50258 50260 50359 50363 4200 7248 232 18637 245 32585 8945 32585
5661 2257 47857 34910 34629 1546 24113 6306 222 4799 117 5916
11284 4479 118 4479 118 22220 244 23575 29454 11 220 18573
223 18573 223 18573 223 10928 3581 24113 11016 8350 4511 50257]]
[' 看羊狗跑前跑後一隻精飛的山雀惹得它旺旺搖幾聲 , 翁翁翁地在山間回到 ']
ok..........

3) The command to use NPU for inference is as follows, which by default converts
test_data/1.wav audio to text.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/Audio/Speech_Recognotion/onnx_whisper_smal
l_multi_language$ python3 inference_npu.py
......
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success
[[50258 50260 50359 50363 3405 26372 5157 17 6939 9356 6890 5708
44237 19425 27905 2862 223 16206 14696 227 21030 96 16206 47402
49500 231 21001 39553 7391 255 5155 46563 38291 224 21001 4035
18214 45277 43362 34719 9890 96 27408 50257]]
['1993 年 2 月 23 日上午四川省安悅縣安源鄉五村彭家姑嫂五人進城構置衣服 ']
ok..........

3.44.5.3. onnx_whisper_tiny_multi_language Case

The onnx_whisper_tiny_multi_language speech recognition case is used to convert
audio files into text. The testing steps are as follows:
1) Go to the onnx_hisper_tinymulti_1anguage directory.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/Audio/Speech_Recognotion/onnx_whisper_tiny_multi_language
```


2) The command to use CPU for inference is shown below, which by default converts
test_data/1.wav audio to text.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/Audio/Speech_Recognotion/onnx_whisper_tiny
_multi_language$ python3 inference_onnx.py --audio test_data/1.wav --onnx_path \
model/whisper_tiny_multilang_encoder.onnx
......
test_data/1.wav
[[50361 220 3588 4438 1541 29993 19550 21596 1546 34592 7626 1543
50258 50260 50359 50363 3405 26372 5157 17 6939 9356 6890 5708
44237 11 19425 27905 2862 223 16206 6939 16853 123 16206 14812
15106 21001 39553 7391 255 5155 46563 38291 224 21001 4035 36700
45277 1787 253 34719 9890 96 27408 1543 50257]]
['1993 年 2 月 23 日上午 , 四川省安月线安元相五村彭家姑嫂五人进城够置衣服。 ']

3) The command to use NPU for inference is as follows, which by default converts
test_data/1.wav audio to text.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/Audio/Speech_Recognotion/onnx_whisper_smal
l_multi_language$ python3 inference_npu.py
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
test_data/1.wav
npu: noe_create_job success
npu: noe_clean_job success
[[50361 220 3588 4438 1541 29993 19550 21596 1546 34592 7626 1543
50258 50260 50359 50363 3405 26372 5157 17 6939 9356 6890 5708
44237 11 19425 27905 2862 223 16206 6939 21030 96 16206 14812
15106 21001 39553 7391 255 5155 46563 38291 224 21001 4035 11957
114 11336 1787 253 30118 9890 96 27408 1543 50257]]
['1993 年 2 月 23 日上午 , 四川省安月縣安元相五村彭家姑嫂五人競成够治衣服。 ']
npu: noe_unload_graph success
npu: noe_deinit_context success

### 3.44.6. Testing Methods for BEV Models in ComputeVision

Before testing the model, please install the dependency packages according to
the instructions in the section on installing NPU dependencies , otherwise the test will
report errors.

3.44.6.1. onnx_BEV_RoadSeg Case

The core function of the BEV_RoadSeg model is to segment the drivable road area
from the perspective of the onboard camera and convert the segmentation results into a
bird's-eye view, providing vehicles with a top-down, easy to understand "road map".

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/BEV/onnx_BEV_RoadSeg
```


2) The command to use CPU for inference is as follows, using the image in the test_data
folder by default.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/BEV/onnx_BEV_RoadSeg

```console
$ python3 inference_onnx.py
```


3) The inference result is as follows:
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/BEV/onnx_BEV_RoadSeg

```console
$ ls output/onnx_1.png
output/onnx_1.png
```



![p283](img/p283-2.jpg)


4) The command to use NPU for inference is as follows, and the default image used is
the image in the test_data folder.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/BEV/onnx_BEV_RoadSeg

```console
$ python3 inference_npu.py
npu: noe_init_context success
npu: noe_load_graph success
```

Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success

5) The inference result is as follows:
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/BEV/onnx_BEV_RoadSeg

```console
$ ls output/npu_1.png
output/npu_1.png
```



![p284](img/p284-2.jpg)


### 3.44.7. Testing Methods for Body-Analysis Models in ComputeVision

Before testing the model, please install the dependency packages according to
the instructions in the section on i nstalling NPU dependencies , otherwise the test will
report errors.

3.44.7.1. onnx_age_googlenet Case

This is an inference case using the GoogleNet model for age segmentation
prediction.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Body_Analysis/onnx_age_googlenet
```


2) The command to use CPU for inference is as follows. The default image used is the
image in the test_data folder, and the inference result is 25-32 years old.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Body_Analysis/onnx_age_googl
enet$ python3 inference_onnx.py
......
test_data/test.jpg
(25-32): 0.99993753

3) The command to use NPU for inference is as follows. The default image used is the
image in the test_data folder, and the inference result is 25-32 years old.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Body_Analysis/onnx_age_googl
enet$ python3 inference_npu.py
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
test_data/test.jpg
(25-32): 0.9999454
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success

3.44.7.2. onnx_gender_googlenet Case

This case is used to infer the gender of the characters in the picture.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Body_Analysis/onnx_gender_googlenet
```


2) The command to use CPU for inference is shown below. This case is used to infer the
gender of the person in the test_data/test.jpg image. From the output, it can be seen that
the recognition result is male.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Body_Analysis/onnx_gender_go
oglenet$ python3 inference_onnx.py
......
test_data/test.jpg
Male: 0.99999356

3) The command to use NPU for inference is shown below. This case is used to infer the
gender of the character in the test_data/test.jpg image. From the output, it can be seen that
the recognition result is male.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Body_Analysis/onnx_gender_go
oglenet$ python3 inference_npu.py
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
test_data/test.jpg
Male: 0.9999999
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success

### 3.44.8. Testing Methods for Depth-Estimation Class Models in

ComputeVision
Before testing the model, please install the dependency packages according to
the instructions in the section on installing NPU dependencies , otherwise the test will
report errors.

3.44.8.1. onnx_depth_anything_v2 Case

This case involves estimating depth information from a single RGB image - that is,
predicting the distance between each pixel in the image and the camera based on a regular
2D image, and generating a corresponding depth map.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Depth_Estimation/onnx_depth_anything_v2
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Depth_Estimation/onnx_depth_
anything_v2$ python3 inference_onnx.py
3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Depth_Estimation/onnx_depth_
anything_v2$ ls output/
onnx_2.jpeg onnx_dog.jpg


![p287](img/p287-2.jpg)



![p287](img/p287-3.jpg)


4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Depth_Estimation/onnx_depth_
anything_v2$ python3 inference_npu.py
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Depth_Estimation/onnx_depth_
anything_v2$ ls output
npu_2.jpeg npu_dog.jpg


![p288](img/p288-2.jpg)



![p288](img/p288-3.jpg)


3.44.8.2. onnx_fsre_depth Case

FSRE Depth is an advanced framework designed specifically for high-precision
monocular depth estimation. Its core value lies in the ability to generate accurate depth
maps from a single RGB image through multi-scale feature fusion and robust
enhancement techniques, without relying on additional hardware such as stereo vision or
LiDAR.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Depth_Estimation/onnx_fsre_depth
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Depth_Estimation/onnx_fsre_de
pth$ python3 inference_onnx.py


![p288](img/p288-4.jpg)


3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Depth_Estimation/onnx_fsre_de
pth$ ls output
onnx_1.png


![p289](img/p289-2.jpg)


4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Depth_Estimation/onnx_fsre_de
pth$ python3 inference_npu.py
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success


![p289](img/p289-3.jpg)


5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Depth_Estimation/onnx_fsre_de
pth$ ls output
npu_1.png


![p290](img/p290-2.jpg)


3.44.8.3. onnx_MiDaS_v2 Case

MiDaS2v2 is a universal monocular depth estimation model that can convert a
regular RGB image into a high-quality depth map.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Depth_Estimation/onnx_MiDaS_v2
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Depth_Estimation/onnx_MiDaS
_v2$ python3 inference_onnx.py
......
initialize
loading model...
processing ./test_data/1.jpg
Inference time: 202.13 ms
processing ./test_data/2.jpg
Inference time: 196.28 ms
processing ./test_data/3.jpg
Inference time: 189.92 ms
Finished

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Depth_Estimation/onnx_MiDaS
_v2$ ls output
onnx_1.png onnx_2.png onnx_3.png


![p291](img/p291-2.jpg)



![p291](img/p291-3.jpg)



![p291](img/p291-4.jpg)


4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Depth_Estimation/onnx_MiDaS
_v2$ python3 inference_npu.py
initialize
loading model...
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
processing ./test_data/1.jpg
Inference time: 4.73 ms
processing ./test_data/2.jpg
Inference time: 6.33 ms
processing ./test_data/3.jpg
Inference time: 6.52 ms
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success
finished

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Depth_Estimation/onnx_MiDaS
_v2$ ls output
npu_1.png npu_2.png npu_3.png


![p292](img/p292-2.jpg)



![p292](img/p292-4.jpg)


### 3.44.9. Testing Methods for Face_Setection Class Models in

ComputeVision
Before testing the model, please install the dependency packages according to
the instructions in the section on installing NPU dependencies , otherwise the test will
report errors.

3.44.9.1. onnx_centerface Case

This case is used for real-time face detection and localization - finding the positions
of all faces from an image and marking them.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Face_Detection/onnx_centerface
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Face_Detection/onnx_centerface

```console
$ python3 inference_onnx.py
......
cpu times = 0:00:00.169547
cpu times = 0:00:00.178297
```


3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Face_Detection/onnx_centerface

```console
$ ls output
onnx_test1.JPEG onnx_test2.JPEG
```



![p293](img/p293-2.jpg)



![p293](img/p293-3.jpg)


4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Face_Detection/onnx_centerface

```console
$ python3 inference_npu.py
npu: noe_init_context success
npu: noe_load_graph success
```

Input tensor count is 1.
Output tensor count is 4.
npu: noe_create_job success
npu times = 0:00:00.009426
npu times = 0:00:00.008288
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Face_Detection/onnx_centerface

```console
$ ls output
npu_test1.JPEG npu_test2.JPEG
```



![p293](img/p293-5.jpg)



![p293](img/p293-4.jpg)

3.44.9.2. onnx_facenet Case

This case is used for facial recognition, mainly for facial feature extraction and
comparison.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Face_Detection/onnx_facenet
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.

```console
oorangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Face_Detection/onnx_facenet$
python3 inference_onnx.py
......
['./test_data/Anthony_Hopkins.jpg', './test_data/test2.JPEG', './test_data/test1.JPEG']
./test_data/Anthony_Hopkins.jpg
detect 1 faces
100%|████████████████████████1/1 [00:03<00:00, 3.14s/it]
./test_data/test2.JPEG
detect 6 faces
......
100%|████████████████████████| 1/1 [00:03<00:00, 3.13s/it]
./test_data/test1.JPEG
detect 7 faces
......
100%|████████████████████████1/1 [00:03<00:00, 3.11s/it]
```


3) The images generated by inference will be saved in the output directory.

```console
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Face_Detection/onnx_facenet$ l
s output
onnx_Anthony_Hopkins.jpg onnx_test1.JPEG onnx_test2.JPEG
```



![p295](img/p295-2.jpg)



![p295](img/p295-3.jpg)



![p295](img/p295-4.jpg)


4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference.

```console
oorangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Face_Detection/onnx_facenet$
python3 inference_npu.py
['./test_data/Anthony_Hopkins.jpg', './test_data/test2.JPEG', './test_data/test1.JPEG']
npu: noe_init_context success
npu: noe_load_graph success
```

Input tensor count is 1.
Output tensor count is 6.
npu: noe_create_job success
./test_data/Anthony_Hopkins.jpg
detect 1 faces
100%|████████████████████████| 1/1 [00:03<00:00, 3.13s/it]
./test_data/test2.JPEG
detect 6 faces
......
100%|████████████████████████| 1/1 [00:03<00:00, 3.13s/it]
./test_data/test1.JPEG
detect 7 faces
......
100%|████████████████████████| 1/1 [00:03<00:00, 3.13s/it]
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success

5) The images generated by inference will be saved in the output directory.
oorangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Face_Detection/onnx_face
net$ ls output
npu_Anthony_Hopkins.jpg npu_test1.JPEG npu_test2.JPEG


![p297](img/p297-2.jpg)



![p297](img/p297-3.jpg)



![p297](img/p297-4.jpg)

3.44.9.3. onnx_rfb_320 Case

This case is used to quickly detect the position of faces in images and output
bounding boxes.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Face_Detection/onnx_rfb_320
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Face_Detection/onnx_rfb_3
20$ python3 inference_onnx.py

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Face_Detection/onnx_rfb_3
20$ ls output
onnx_Anthony_Hopkins.jpg onnx_test1.JPEG onnx_test2.JPEG


![p298](img/p298-2.jpg)



![p298](img/p298-4.jpg)



![p298](img/p298-3.jpg)

4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Face_Detection/onnx_rfb_3
20$ python3 inference_npu.py
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 2.
npu: noe_create_job success
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success

5) The images generated by inference will be saved in the output directory.

```console
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Face_Detection/onnx_rfb_320$
ls output
npu_Anthony_Hopkins.jpg npu_test1.JPEG npu_test2.JPEG
```



![p299](img/p299-2.jpg)



![p299](img/p299-4.jpg)



![p299](img/p299-3.jpg)


### 3.44.10. Testing Method for Face_Secognition Class Models in

ComputeVision
Before testing the model, please install the dependency packages according to
the instructions in the section on installing NPU dependencies , otherwise the test will
report errors.

3.44.10.1. onnx_scrfd_arcface Case

This case combines facial detection and facial recognition, which can detect the
position of the face and perform facial identity recognition.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Face_Recognition/onnx_scrfd_arcface
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Face_Recognition/onnx_scrfd_a
rcface$ python3 inference_onnx.py --det_onnx_path ./model/det_10g.onnx \
--rec_onnx_path ./model/w600k_r50.onnx --faces-dir ./datasets/faces --image_path test_data

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Face_Recognition/onnx_scr
fd_arcface$ ls output
onnx_test1.png onnx_test2.png


![p301](img/p301-2.jpg)



![p301](img/p301-3.jpg)


4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Face_Recognition/onnx_scrfd_a
rcface$ python3 inference_npu.py --det_model_path ./scrfd.cix --rec_model_path ./arcface.cix \
--faces-dir ./datasets/faces --image_path test_data
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 9.
npu: noe_create_job success
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
./datasets/faces/Phoebe.png
./datasets/faces/Chandler.png
./datasets/faces/Monica.png
./datasets/faces/Rachel.png
./datasets/faces/Ross.png
./datasets/faces/Joey.png
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Face_Recognition/onnx_scrfd_a
rcface$ ls output
npu_test1.png npu_test2.png


![p303](img/p303-2.jpg)



![p303](img/p303-3.jpg)


### 3.44.11. Testing Method for Image_Classification Class Models in

ComputeVision
Before testing the model, please install the dependency packages according to
the instructions in the section on installing NPU dependencies , otherwise the test will
report errors.
3.44.11.1. onnx_inception_v3 Case

This case is used to classify images.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_inception_v3/
```


2) The command to use CPU for inference is shown below. In this case, the images in the
test_data folder will be classified, and the output shows that the model successfully
recognized various objects.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_ince
ption_v3$ python3 inference_onnx.py --images test_data --onnx_path \
model/inception_v3_Opset16_sim.onnx
......
image path : test_data/ILSVRC2012_val_00037133.JPEG
ice bear, polar bear, Ursus Maritimus, Thalarctos maritimus
image path : test_data/ILSVRC2012_val_00002899.JPEG
rock python, rock snake, Python sebae
image path : test_data/ILSVRC2012_val_00045790.JPEG
Yorkshire terrier
image path : test_data/ILSVRC2012_val_00021564.JPEG
coucal
image path : test_data/ILSVRC2012_val_00024154.JPEG
Ibizan hound, Ibizan Podenco

3) The command to use NPU for inference is shown below. In this case, the images in
the test_data folder will be classified, and the output shows that the model successfully
recognized various objects.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_ince
ption_v3$ python3 inference_npu.py --images test_data --model_path inception_v3.cix
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
image path : test_data/ILSVRC2012_val_00037133.JPEG
ice bear, polar bear, Ursus Maritimus, Thalarctos maritimus
image path : test_data/ILSVRC2012_val_00002899.JPEG
rock python, rock snake, Python sebae
image path : test_data/ILSVRC2012_val_00045790.JPEG
Yorkshire terrier
image path : test_data/ILSVRC2012_val_00021564.JPEG
coucal
image path : test_data/ILSVRC2012_val_00024154.JPEG
Ibizan hound, Ibizan Podenco
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success

3.44.11.2. onnx_mobilenet_v2 Case

This case is used to classify images.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_mobilenet_v2
```


2) The command to use CPU for inference is shown below. In this case, the images in the
test_data folder will be classified, and the output shows that the model successfully
recognized various objects.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_mob
ilenet_v2$ python3 inference_onnx.py --images test_data --onnx_path model/mobilenetv2-7.onnx
......
image path : test_data/ILSVRC2012_val_00037133.JPEG
ice bear, polar bear, Ursus Maritimus, Thalarctos maritimus
image path : test_data/ILSVRC2012_val_00002899.JPEG
rock python, rock snake, Python sebae
image path : test_data/ILSVRC2012_val_00045790.JPEG
Yorkshire terrier
image path : test_data/ILSVRC2012_val_00021564.JPEG
coucal
image path : test_data/ILSVRC2012_val_00024154.JPEG
Ibizan hound, Ibizan Podenco

3) The command to use NPU for inference is shown below. In this case, the images in
the test_data folder will be classified, and the output shows that the model successfully
recognized various objects.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_mob
ilenet_v2$ python3 inference_npu.py --images test_data --model_path mobilenet_v2.cix
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
image path : test_data/ILSVRC2012_val_00037133.JPEG
ice bear, polar bear, Ursus Maritimus, Thalarctos maritimus
image path : test_data/ILSVRC2012_val_00002899.JPEG
boa constrictor, Constrictor constrictor
image path : test_data/ILSVRC2012_val_00045790.JPEG
Yorkshire terrier
image path : test_data/ILSVRC2012_val_00021564.JPEG
coucal
image path : test_data/ILSVRC2012_val_00024154.JPEG
Ibizan hound, Ibizan Podenco
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success

3.44.11.3. onnx_mobilenet_v2_12_int8 Case

This case is used to classify images.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_mobilenet_v2_12_int8
```


2) The command to use CPU for inference is shown below. In this case, the images in the
test_data folder will be classified, and the output shows that the model successfully
recognized various objects.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_mob
ilenet_v2_12_int8$ python3 inference_onnx.py --EP CPU
image path : ./test_data/ILSVRC2012_val_00024154.JPEG
Ibizan hound, Ibizan Podenco
image path : ./test_data/ILSVRC2012_val_00045790.JPEG
Yorkshire terrier
image path : ./test_data/ILSVRC2012_val_00002899.JPEG
rock python, rock snake, Python sebae
image path : ./test_data/ILSVRC2012_val_00021564.JPEG
coucal
image path : ./test_data/ILSVRC2012_val_00037133.JPEG
ice bear, polar bear, Ursus Maritimus, Thalarctos maritimus

3) The command to use NPU for inference is shown below. In this case, the images in
the test_data folder will be classified, and the output shows that the model successfully
recognized various objects.
a. Install the onnxrruntime_zhouyi package. Please refer to the instructions in the
section on installing onnxrruntime_zhouyi for installation methods .
b. Set the environment variables.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_mob
ilenet_v2_12_int8$ export \
LD_LIBRARY_PATH=/usr/share/cix/lib/onnxruntime:$LD_LIBRARY_PATH
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_mob
ilenet_v2_12_int8$ export OPERATOR_PATH=/usr/share/cix/lib/onnxruntime/operator
c. Run the following command for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_mob
ilenet_v2_12_int8$ python3 inference_onnx.py --EP NPU
image path : ./test_data/ILSVRC2012_val_00024154.JPEG
Ibizan hound, Ibizan Podenco
image path : ./test_data/ILSVRC2012_val_00045790.JPEG
Yorkshire terrier
image path : ./test_data/ILSVRC2012_val_00002899.JPEG
rock python, rock snake, Python sebae
image path : ./test_data/ILSVRC2012_val_00021564.JPEG
coucal
image path : ./test_data/ILSVRC2012_val_00037133.JPEG
ice bear, polar bear, Ursus Maritimus, Thalarctos maritimus
Total errors: 0, warnings: 0

3.44.11.4. onnx_mobilenet_v2_12_qdq Case

This case is used to classify images.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_mobilenet_v2_12_qdq
```


2) The command to use CPU for inference is shown below. In this case, the images in the
test_data folder will be classified, and the output shows that the model successfully
recognized various objects.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_mob
ilenet_v2_12_qdq$ python3 inference_onnx.py --EP CPU
image path : ./test_data/ILSVRC2012_val_00024154.JPEG
Ibizan hound, Ibizan Podenco
image path : ./test_data/ILSVRC2012_val_00045790.JPEG
Yorkshire terrier
image path : ./test_data/ILSVRC2012_val_00002899.JPEG
rock python, rock snake, Python sebae
image path : ./test_data/ILSVRC2012_val_00021564.JPEG
coucal
image path : ./test_data/ILSVRC2012_val_00037133.JPEG
ice bear, polar bear, Ursus Maritimus, Thalarctos maritimus

3) The command to use NPU for inference is shown below. In this case, the images in
the test_data folder will be classified, and the output shows that the model successfully
recognized various objects.
a. Install the onnxrruntime_zhouyi package. Please refer to the instructions in the
section on installing onnxrruntime_zhouyi for installation methods .
b. Set the environment variables.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_mob
ilenet_v2_12_qdq$ export \
LD_LIBRARY_PATH=/usr/share/cix/lib/onnxruntime:$LD_LIBRARY_PATH
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_mob
ilenet_v2_12_qdq$ export OPERATOR_PATH=/usr/share/cix/lib/onnxruntime/operator
c. Run the following command for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_mob
ilenet_v2_12_qdq$ python3 inference_onnx.py --EP NPU
image path : ./test_data/ILSVRC2012_val_00024154.JPEG
Ibizan hound, Ibizan Podenco
image path : ./test_data/ILSVRC2012_val_00045790.JPEG
Yorkshire terrier
image path : ./test_data/ILSVRC2012_val_00002899.JPEG
rock python, rock snake, Python sebae
image path : ./test_data/ILSVRC2012_val_00021564.JPEG
coucal
image path : ./test_data/ILSVRC2012_val_00037133.JPEG
ice bear, polar bear, Ursus Maritimus, Thalarctos maritimus
Total errors: 0, warnings: 0

3.44.11.5. onnx_resnet_v1_101 Case

This case is used to classify images.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_resnet_v1_101
```


2) The command to use CPU for inference is shown below. In this case, the images in the
test_data folder will be classified, and the output shows that the model successfully
recognized various objects.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_resn
et_v1_101$ python3 inference_onnx.py --images test_data --onnx_path \
model/resnet101-v1-7.onnx
......
image path : test_data/ILSVRC2012_val_00037133.JPEG
ice bear, polar bear, Ursus Maritimus, Thalarctos maritimus
image path : test_data/ILSVRC2012_val_00002899.JPEG
rock python, rock snake, Python sebae
image path : test_data/ILSVRC2012_val_00045790.JPEG
Yorkshire terrier
image path : test_data/ILSVRC2012_val_00021564.JPEG
coucal
image path : test_data/ILSVRC2012_val_00024154.JPEG
Ibizan hound, Ibizan Podenco

3) The command to use NPU for inference is shown below. In this case, the images in
the test_data folder will be classified, and the output shows that the model successfully
recognized various objects.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_resn
et_v1_101$ python3 inference_npu.py --images test_data --model_path resnet_v1_101.cix
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
image path : test_data/ILSVRC2012_val_00037133.JPEG
ice bear, polar bear, Ursus Maritimus, Thalarctos maritimus
image path : test_data/ILSVRC2012_val_00002899.JPEG
rock python, rock snake, Python sebae
image path : test_data/ILSVRC2012_val_00045790.JPEG
Yorkshire terrier
image path : test_data/ILSVRC2012_val_00021564.JPEG
coucal
image path : test_data/ILSVRC2012_val_00024154.JPEG
Ibizan hound, Ibizan Podenco
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success

3.44.11.6. onnx_resnet_v1_12_int8 Case

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_resnet_v1_12_int8
```


2) The command to use CPU for inference is shown below. In this case, the images in the
test_data folder will be classified, and the output shows that the model successfully
recognized various objects.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_resn
et_v1_12_int8$ python3 inference_onnx.py --EP CPU
image path : ./test_data/ILSVRC2012_val_00024154.JPEG
Ibizan hound, Ibizan Podenco
image path : ./test_data/ILSVRC2012_val_00045790.JPEG
Yorkshire terrier
image path : ./test_data/ILSVRC2012_val_00002899.JPEG
rock python, rock snake, Python sebae
image path : ./test_data/ILSVRC2012_val_00021564.JPEG
coucal
image path : ./test_data/ILSVRC2012_val_00037133.JPEG
ice bear, polar bear, Ursus Maritimus, Thalarctos maritimus

3) The command to use NPU for inference is shown below. In this case, the images in
the test_data folder will be classified, and the output shows that the model successfully
recognized various objects.
a. Install the onnxrruntime_zhouyi package. Please refer to the instructions in the
section on installing onnxrruntime_zhouyi for installation methods .
b. Set the environment variables.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_resn
et_v1_12_int8$ export \
LD_LIBRARY_PATH=/usr/share/cix/lib/onnxruntime:$LD_LIBRARY_PATH
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_resn
et_v1_12_int8$ export OPERATOR_PATH=/usr/share/cix/lib/onnxruntime/operator
c. Run the following command for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_resn
et_v1_12_int8$ python3 inference_onnx.py --EP NPU
image path : ./test_data/ILSVRC2012_val_00024154.JPEG
Ibizan hound, Ibizan Podenco
image path : ./test_data/ILSVRC2012_val_00045790.JPEG
Yorkshire terrier
image path : ./test_data/ILSVRC2012_val_00002899.JPEG
rock python, rock snake, Python sebae
image path : ./test_data/ILSVRC2012_val_00021564.JPEG
coucal
image path : ./test_data/ILSVRC2012_val_00037133.JPEG
ice bear, polar bear, Ursus Maritimus, Thalarctos maritimus
Total errors: 0, warnings: 0

3.44.11.7. onnx_resnet_v1_12_qdq Case

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_resnet_v1_12_qdq
```


2) The command to use CPU for inference is shown below. In this case, the images in the
test_data folder will be classified, and the output shows that the model successfully
recognized various objects.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classificationonnx_resne
t_v1_12_qdq$ python3 inference_onnx.py --EP CPU
image path : ./test_data/ILSVRC2012_val_00024154.JPEG
Ibizan hound, Ibizan Podenco
image path : ./test_data/ILSVRC2012_val_00045790.JPEG
Yorkshire terrier
image path : ./test_data/ILSVRC2012_val_00002899.JPEG
rock python, rock snake, Python sebae
image path : ./test_data/ILSVRC2012_val_00021564.JPEG
coucal
image path : ./test_data/ILSVRC2012_val_00037133.JPEG
ice bear, polar bear, Ursus Maritimus, Thalarctos maritimus

3) The command to use NPU for inference is shown below. In this case, the images in
the test_data folder will be classified, and the output shows that the model successfully
recognized various objects.
a. Install the onnxrruntime_zhouyi package. Please refer to the instructions in the
section on installing onnxrruntime_zhouyi for installation methods .
b. Set the environment variables.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_resn
et_v1_12_qdq$ export \
LD_LIBRARY_PATH=/usr/share/cix/lib/onnxruntime:$LD_LIBRARY_PATH
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_resn
et_v1_12_qdq$ export OPERATOR_PATH=/usr/share/cix/lib/onnxruntime/operator
c. Run the following command for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_resn
et_v1_12_qdq$ python3 inference_onnx.py --EP NPU
image path : ./test_data/ILSVRC2012_val_00024154.JPEG
Ibizan hound, Ibizan Podenco
image path : ./test_data/ILSVRC2012_val_00045790.JPEG
Yorkshire terrier
image path : ./test_data/ILSVRC2012_val_00002899.JPEG
rock python, rock snake, Python sebae
image path : ./test_data/ILSVRC2012_val_00021564.JPEG
coucal
image path : ./test_data/ILSVRC2012_val_00037133.JPEG
ice bear, polar bear, Ursus Maritimus, Thalarctos maritimus
Total errors: 0, warnings: 0

3.44.11.8. onnx_resnet_v1_50 Case

This case is used to classify images.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_resnet_v1_50
```


2) The command to use CPU for inference is shown below. In this case, the images in the
test_data folder will be classified, and the output shows that the model successfully
recognized various objects.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_resn
et_v1_50$ python3 inference_onnx.py --images test_data --onnx_path \
model/resnet50-v1-12-sim.onnx
......
image path : test_data/ILSVRC2012_val_00037133.JPEG
ice bear, polar bear, Ursus Maritimus, Thalarctos maritimus
image path : test_data/ILSVRC2012_val_00002899.JPEG
rock python, rock snake, Python sebae
image path : test_data/ILSVRC2012_val_00045790.JPEG
Yorkshire terrier
image path : test_data/ILSVRC2012_val_00021564.JPEG
coucal
image path : test_data/ILSVRC2012_val_00024154.JPEG
Ibizan hound, Ibizan Podenco

3) The command to use NPU for inference is shown below. In this case, the images in
the test_data folder will be classified, and the output shows that the model successfully
recognized various objects.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_resn
et_v1_50$ python3 inference_npu.py --images test_data --model_path resnet_v1_50.cix
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
image path : test_data/ILSVRC2012_val_00037133.JPEG
ice bear, polar bear, Ursus Maritimus, Thalarctos maritimus
image path : test_data/ILSVRC2012_val_00002899.JPEG
rock python, rock snake, Python sebae
image path : test_data/ILSVRC2012_val_00045790.JPEG
Yorkshire terrier
image path : test_data/ILSVRC2012_val_00021564.JPEG
coucal
image path : test_data/ILSVRC2012_val_00024154.JPEG
Ibizan hound, Ibizan Podenco
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success

3.44.11.9. onnx_vgg_16 Case

This case is used to classify images.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_vgg_16
```


2) The command to use CPU for inference is shown below. In this case, the images in the
test_data folder will be classified, and the output shows that the model successfully
recognized the objects in the images.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_vgg
_16$ python3 inference_onnx.py --images test_data/ILSVRC2012_val_00002899.JPEG \
--onnx_path model/vgg16-7.onnx

image path : test_data/ILSVRC2012_val_00002899.JPEG
rock python, rock snake, Python sebae

3) The command to use NPU for inference is shown below. In this case, the images in
the test_data folder will be classified, and the output shows that the model successfully
recognized the objects in the images.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_vgg
_16$ python3 inference_npu.py --images test_data/ILSVRC2012_val_00002899.JPEG \
--model_path vgg_16.cix

npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
image path : test_data/ILSVRC2012_val_00002899.JPEG
rock python, rock snake, Python sebae
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success

3.44.11.10. onnx_vgg16_12_int8 Case

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_vgg16_12_int8
```


2) The command to use CPU for inference is shown below. In this case, the images in the
test_data folder will be classified, and the output shows that the model successfully
recognized various objects.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_vgg
16_12_int8$ python3 inference_onnx.py --EP CPU
image path : ./test_data/ILSVRC2012_val_00024154.JPEG
Ibizan hound, Ibizan Podenco
image path : ./test_data/ILSVRC2012_val_00045790.JPEG
Yorkshire terrier
image path : ./test_data/ILSVRC2012_val_00002899.JPEG
rock python, rock snake, Python sebae
image path : ./test_data/ILSVRC2012_val_00021564.JPEG
coucal
image path : ./test_data/ILSVRC2012_val_00037133.JPEG
ice bear, polar bear, Ursus Maritimus, Thalarctos maritimus

3) The command to use NPU for inference is shown below. In this case, the images in
the test_data folder will be classified, and the output shows that the model successfully
recognized various objects.
a. Install the onnxrruntime_zhouyi package. Please refer to the instructions in the
section on installing onnxrruntime_zhouyi for installation methods .
b. Set the environment variables.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_vgg
16_12_int8$ export \
LD_LIBRARY_PATH=/usr/share/cix/lib/onnxruntime:$LD_LIBRARY_PATH
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_vgg
16_12_int8$ export OPERATOR_PATH=/usr/share/cix/lib/onnxruntime/operator
c. Run the following command for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_vgg
16_12_int8$ python3 inference_onnx.py --EP NPU
image path : ./test_data/ILSVRC2012_val_00024154.JPEG
Ibizan hound, Ibizan Podenco
image path : ./test_data/ILSVRC2012_val_00045790.JPEG
Yorkshire terrier
image path : ./test_data/ILSVRC2012_val_00002899.JPEG
rock python, rock snake, Python sebae
image path : ./test_data/ILSVRC2012_val_00021564.JPEG
coucal
image path : ./test_data/ILSVRC2012_val_00037133.JPEG
ice bear, polar bear, Ursus Maritimus, Thalarctos maritimus
Total errors: 0, warnings: 0

3.44.11.11. onnx_vgg16_12_qdq Case

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_vgg16_12_qdq
```


2) The command to use CPU for inference is shown below. In this case, the images in the
test_data folder will be classified, and the output shows that the model successfully
recognized various objects.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_vgg
16_12_qdq$ python3 inference_onnx.py --EP CPU
image path : ./test_data/ILSVRC2012_val_00024154.JPEG
Ibizan hound, Ibizan Podenco
image path : ./test_data/ILSVRC2012_val_00045790.JPEG
Yorkshire terrier
image path : ./test_data/ILSVRC2012_val_00002899.JPEG
rock python, rock snake, Python sebae
image path : ./test_data/ILSVRC2012_val_00021564.JPEG
coucal
image path : ./test_data/ILSVRC2012_val_00037133.JPEG
ice bear, polar bear, Ursus Maritimus, Thalarctos maritimus

3) The command to use NPU for inference is shown below. In this case, the images in
the test_data folder will be classified, and the output shows that the model successfully
recognized various objects.
a. Install the onnxrruntime_zhouyi package. Please refer to the instructions in the
section on installing onnxrruntime_zhouyi for installation methods .
b. Set the environment variables.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_vgg
16_12_qdq$ export \
LD_LIBRARY_PATH=/usr/share/cix/lib/onnxruntime:$LD_LIBRARY_PATH
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_vgg
16_12_qdq$ export OPERATOR_PATH=/usr/share/cix/lib/onnxruntime/operator
c. Run the following command for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_vgg
16_12_qdq$ python3 inference_onnx.py --EP NPU
image path : ./test_data/ILSVRC2012_val_00024154.JPEG
Ibizan hound, Ibizan Podenco
image path : ./test_data/ILSVRC2012_val_00045790.JPEG
Yorkshire terrier
image path : ./test_data/ILSVRC2012_val_00002899.JPEG
rock python, rock snake, Python sebae
image path : ./test_data/ILSVRC2012_val_00021564.JPEG
coucal
image path : ./test_data/ILSVRC2012_val_00037133.JPEG
ice bear, polar bear, Ursus Maritimus, Thalarctos maritimus
Total errors: 0, warnings: 0
3.44.11.12. onnx_vit-base-16-224 Case

This case is used to classify images.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_vit-base-16-224
```


2) The command to use CPU for inference is shown below. In this case, the images in the
test_data folder will be classified, and the output shows that the model successfully
recognized various objects.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_vit-b
ase-16-224$ python3 inference_onnx.py
......
image path : test_data/ILSVRC2012_val_00037133.JPEG
ice bear, polar bear, Ursus Maritimus, Thalarctos maritimus
image path : test_data/ILSVRC2012_val_00002899.JPEG
rock python, rock snake, Python sebae
image path : test_data/ILSVRC2012_val_00045790.JPEG
Yorkshire terrier
image path : test_data/ILSVRC2012_val_00021564.JPEG
coucal
image path : test_data/ILSVRC2012_val_00024154.JPEG
Ibizan hound, Ibizan Podenco

3) The command to use NPU for inference is shown below. In this case, the images in
the test_data folder will be classified, and the output shows that the model successfully
recognized various objects.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_vit-b
ase-16-224$ python3 inference_npu.py
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
image path : test_data/ILSVRC2012_val_00037133.JPEG
ice bear, polar bear, Ursus Maritimus, Thalarctos maritimus
image path : test_data/ILSVRC2012_val_00002899.JPEG
rock python, rock snake, Python sebae
image path : test_data/ILSVRC2012_val_00045790.JPEG
Yorkshire terrier
image path : test_data/ILSVRC2012_val_00021564.JPEG
coucal
image path : test_data/ILSVRC2012_val_00024154.JPEG
Ibizan hound, Ibizan Podenco
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success

### 3.44.12. Testing Method for Image-Enhancement Class Models in

ComputeVision
Before testing the model, please install the dependency packages according to
the instructions in the section on installing NPU dependencies , otherwise the test will
report errors.

3.44.12.1. onnx_AGLLNet Case

This case is used to enhance blurry and noisy images captured in low light and low
light environments into bright and clear images.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Image_Enhancement/onnx_AGLLNet
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Enhancement/onnx_AG
LLNet$ python3 inference_onnx.py


![p321](img/p321-2.jpg)


3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Enhancement/onnx_
AGLLNet$ ls output
onnx_5047.png


![p321](img/p321-3.jpg)


4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Enhancement/onnx_AG
LLNet$ python3 inference_npu.py
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success


![p322](img/p322-2.jpg)


5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Enhancement/onnx_AG
LLNet$ ls output
npu_5047.png


![p322](img/p322-3.jpg)


3.44.12.2. onnx_nighttime_dehaze Case

This case is used to improve image quality under foggy, blurry, or low visibility
conditions at night, enhancing image clarity and visibility.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Image_Enhancement/onnx_nighttime_dehaze
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Enhancement/onnx_nigh
ttime_dehaze$ python3 inference_onnx.py


![p323](img/p323-2.jpg)


3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Enhancement/onnx_
nighttime_dehaze$ ls output
onnx_511.png


![p323](img/p323-3.jpg)


4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Enhancement/onnx_nigh
ttime_dehaze$ python3 inference_npu.py
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success


![p324](img/p324-2.jpg)


5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Enhancement/onnx_nigh
ttime_dehaze$ ls output
npu_511.png


![p325](img/p325-2.jpg)


3.44.12.3. onnx_pairlie Case

This case significantly improves the quality of low light images by simultaneously
optimizing brightness restoration, noise suppression, and color correction.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Image_Enhancement/onnx_pairlie
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Enhancement/onnx_pairl
ie$ python3 inference_onnx.py


![p326](img/p326-2.jpg)


3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Enhancement/onnx_
pairlie$ ls output
onnx_780.png


![p326](img/p326-3.jpg)


4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Enhancement/onnx_pairl
ie$ python3 inference_npu.py
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 2.
Output tensor count is 1.
npu: noe_create_job success
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success


![p327](img/p327-2.jpg)


5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Enhancement/onnx_pairl
ie$ l s output
npu_780.png


![p327](img/p327-3.jpg)


### 3.44.13. Testing Method for LaneDetected Class Models in

ComputeVision
Before testing the model, please install the dependency packages according to
the instructions in the section on installing NPU dependencies , otherwise the test will
report errors.
3.44.13.1. onnx_lanenet Case

This case is used for lane detection.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Lane_Detection/onnx_lanenet
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Lane_Detection/onnx_lanen
et$ python3 inference_onnx.py
......
(3, 256, 512)
[ WARN:0@2.267] global loadsave.cpp:848 imwrite_ Unsupported depth image for selected
encoder is fallbacked to CV_8U.
(3, 256, 512)


![p328](img/p328-2.jpg)



![p328](img/p328-3.jpg)


3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Lane_Detection/onnx_lanen
et$ ls output
onnx_1.png onnx_2.png


![p328](img/p328-5.jpg)



![p328](img/p328-4.jpg)

4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepis:~/ai_model_hub_25_Q3/models/ComputeVision/Lane_Detection/onnx_lane
net$ python3 inference_npu.py
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 2.
npu: noe_create_job success
(3, 256, 512)
[ WARN:0@1.921] global loadsave.cpp:848 imwrite_ Unsupported depth image for selected
encoder is fallbacked to CV_8U.
(3, 256, 512)
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success


![p329](img/p329-2.jpg)



![p329](img/p329-3.jpg)


5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Lane_Detection/onnx_lanen
et$ ls output
npu_1.png npu_2.png


![p329](img/p329-4.jpg)



![p329](img/p329-5.jpg)

3.44.13.2. onnx_LSTR Case

This case is used for lane detection.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Lane_Detection/onnx_LSTR
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Lane_Detection/onnx_LST
R$ python3 inference_onnx.py


![p330](img/p330-2.jpg)



![p330](img/p330-3.jpg)



![p330](img/p330-5.jpg)



![p330](img/p330-4.jpg)


3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Lane_Detection/onnx_LST
R$ ls output
onnx_1.jpg onnx_2.jpg onnx_3.jpg onnx_4.jpg


![p331](img/p331-2.jpg)



![p331](img/p331-3.jpg)



![p331](img/p331-5.jpg)



![p331](img/p331-4.jpg)


4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Lane_Detection/onnx_LST
R$ python3 inference_npu.py
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 2.
Output tensor count is 2.
npu: noe_create_job success
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success


![p331](img/p331-6.jpg)



![p331](img/p331-7.jpg)



![p332](img/p332-3.jpg)



![p332](img/p332-2.jpg)


5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Lane_Detection/onnx_LST
R$ ls output
npu_1.jpg npu_2.jpg npu_3.jpg npu_4.jpg


![p332](img/p332-4.jpg)



![p332](img/p332-5.jpg)



![p332](img/p332-7.jpg)



![p332](img/p332-6.jpg)


3.44.13.3. onnx_Ultra_Fast_Lane_Detection Case

This case is used for lane detection.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Lane_Detection/onnx_Ultra_Fast_Lane_Detection
```

2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Lane_Detection/onnx_Ultra_Fas
t_Lane_Detection$ python3 inference_onnx.py


![p333](img/p333-2.jpg)


3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Lane_Detection/onnx_Ultra_Fas
t_Lane_Detection$ ls output
onnx_1.jpg


![p333](img/p333-3.jpg)


4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Lane_Detection/onnx_Ultra_Fas
t_Lane_Detection$ python3 inference_npu.py
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success


![p334](img/p334-2.jpg)


5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Lane_Detection/onnx_Ultra_Fas
t_Lane_Detection$ ls output
npu_1.jpg


![p334](img/p334-3.jpg)


3.44.13.4. onnx_Ultra_Fast_Lane_Detection_v2 Case

This case is used for lane detection.
1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Lane_Detection/onnx_Ultra_Fast_Lane_Detection_v2
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Lane_Detection/onnx_Ultra_Fas
t_Lane_Detection_v2$ python3 inference_onnx.py


![p335](img/p335-2.jpg)



![p335](img/p335-3.jpg)



![p335](img/p335-4.jpg)


3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Lane_Detection/onnx_Ultra
_Fast_Lane_Detection_v2$ ls output
onnx_1.jpg onnx_2.jpg onnx_3.jpg


![p336](img/p336-3.jpg)



![p336](img/p336-2.jpg)



![p336](img/p336-4.jpg)


4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Lane_Detection/onnx_Ultra_Fas
t_Lane_Detection_v2$ python3 inference_npu.py
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 4.
npu: noe_create_job success
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success


![p336](img/p336-5.jpg)



![p336](img/p336-6.jpg)



![p337](img/p337-2.jpg)


5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Lane_Detection/onnx_Ultra_Fas
t_Lane_Detection_v2$ ls output
npu_1.jpg npu_2.jpg npu_3.jpg


![p337](img/p337-4.jpg)



![p337](img/p337-3.jpg)



![p337](img/p337-5.jpg)


### 3.44.14. Testing Method for Object Detection Class Models in

ComputeVision
Before testing the model, please install the dependency packages according to
the instructions in the section on installing NPU dependencies , otherwise the test will
report errors.

3.44.14.1. onnx_resnet50_ssd300 Case

This case is used for object detection.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_resnet50_ssd300
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference. At the beginning of the inference process, NVIDIA will download
NVIDIA DeepLearning Exemplars_torchbub from GitHub. Please be patient and wait for
the download to complete. Any warnings during inference can be ignored.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_resnet5
0_ssd300$ python3 inference_onnx.py --image_path test_data --onnx_path \
model/ssd_resnet50_300_sim.onnx

If you cannot download the NVIDIA DeepLearning Exemplars_torchbub compressed file
from Githhub, you can manually set it using the following method, and then the download will
be skipped.
1. Download the NVIDIA DeepLearning Exemplars_torchbub. zip compressed file from the official
tool on the development board download page.


![p338](img/p338-2.jpg)


2. Upload NVIDIA_DeepEarningExemplars_torchhubzip to the Linux system of the development
board.
3. Extract NVIDIA_DeepEarningExemplars_torchhubzip to~/.cache/torch/hub, noting that the
following commands are executed under normal user conditions.

```console
orangepi@orangepi:~$ mkdir -p ~/.cache/torch/hub
orangepi@orangepi:~$ unzip NVIDIA_DeepLearningExamples_torchhub.zip -d ~/.cache/torch/hub
```

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_resnet5
0_ssd300$ ls output
onnx_000000037777.jpg onnx_000000252219.jpg onnx_000000559842.jpg


![p339](img/p339-2.jpg)



![p339](img/p339-3.jpg)



![p340](img/p340-2.jpg)


4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference. At the beginning of the inference process, NVIDIA will download
NVIDIA DeepLearning Exemplars_torchbub from GitHub. Please be patient and wait for
the download to complete. Any warnings during inference can be ignored.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_resnet50_ssd
300$ python3 inference_npu.py --image_path test_data --model_path ssd_300.cix

If you cannot download the NVIDIA DeepLearning Exemplars_torchbub compressed file
from Githhub, you can manually set it using the following method, and then the download will
be skipped.
1. Download the NVIDIA DeepLearning Exemplars_torchbub. zip compressed file from the official
tool on the development board download page.


![p340](img/p340-3.jpg)


2. Upload NVIDIA_DeepEarningExemplars_torchhubzip to the Linux system of the development
board.
3. Extract NVIDIA_DeepEarningExemplars_torchhubzip to~/.cache/torch/hub, noting that the
following commands are executed under normal user conditions.

```console
orangepi@orangepi:~$ mkdir -p ~/.cache/torch/hub
orangepi@orangepi:~$ unzip NVIDIA_DeepLearningExamples_torchhub.zip -d ~/.cache/torch/hub
```


5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_resnet5
0_ssd300$ ls output
npu_000000037777.jpg npu_000000252219.jpg npu_000000559842.jpg


![p341](img/p341-2.jpg)



![p341](img/p341-3.jpg)



![p342](img/p342-2.jpg)


3.44.14.2. onnx_retinanet Case

This case is used for object detection.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_retinanet
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_reti
nanet$ python3 inference_onnx.py

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_reti
nanet$ ls output
onnx_street.jpg


![p343](img/p343-2.jpg)


4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_reti
nanet$ python3 inference_npu.py
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 2.
npu: noe_create_job success
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_reti
nanet$ ls output
npu_street.jpg


![p344](img/p344-2.jpg)


3.44.14.3. onnx_vehicle_detection Case

This case is used for object detection.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_vehicle_detection
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_veh
icle_detection$ python3 inference_onnx.py

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_veh
icle_detection$ ls output
onnx_3.jpg onnx_4.jpg


![p345](img/p345-2.jpg)



![p345](img/p345-3.jpg)


4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detectiononnx_vehi
cle_detection$ python3 inference_npu.py
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 2.
npu: noe_create_job success
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_veh
icle_detection$ ls output
npu_3.jpg npu_4.jpg


![p346](img/p346-2.jpg)



![p346](img/p346-3.jpg)


3.44.14.4. onnx_yolov12_m Case

This case is used for object detection.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yolov12_m
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ov12_m$ python3 inference_onnx.py
......
100%|████████████████████████| 2/2 [00:02<00:00, 1.28s/it]
3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ov12_m$ ls output
onnx_000000007977.jpg onnx_1.jpeg


![p347](img/p347-2.jpg)



![p347](img/p347-3.jpg)


4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ov12_m$ python3 inference_npu.py
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
100%|██████████████████ 2/2 [00:00<00:00, 9.08it/s]
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ov12_m$ ls output
npu_000000007977.jpg npu_1.jpeg


![p348](img/p348-2.jpg)



![p348](img/p348-3.jpg)


3.44.14.5. onnx_yolov12_n Case

This case is used for object detection.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yolov12_n
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ov12_n$ python3 inference_onnx.py

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ov12_n$ ls output
onnx_000000007977.jpg onnx_1.jpeg


![p349](img/p349-2.jpg)



![p349](img/p349-3.jpg)


4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ov12_n$ python3 inference_npu.py

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ov12_n$ ls output
npu_000000007977.jpg npu_1.jpeg


![p349](img/p349-4.jpg)



![p349](img/p349-5.jpg)

3.44.14.6. onnx_yolo_v3 Case

This case is used for object detection.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yolo_v3
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
o_v3$ python3 inference_onnx.py --image_path test_data --onnx_path \
model/yolov3_dynamic_batch.onnx

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
o_v3$ ls output
onnx_bus.jpg


![p350](img/p350-2.jpg)

4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
o_v3$ python3 inference_npu.py --image_path test_data --model_path yolo_v3.cix

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
o_v3$ ls output
npu_bus.jpg


![p351](img/p351-2.jpg)


3.44.14.7. onnx_yolov8_l Case

This case is used for object detection.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yolov8_l
```

2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ov8_l$ python3 inference_onnx.py --image_path test_data --onnx_path model/yolov8l.onnx

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ov8_l$ ls output
onnx_1.jpeg onnx_ILSVRC2012_val_00004704.JPEG


![p352](img/p352-2.jpg)



![p352](img/p352-3.jpg)


4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ov8_l$ python3 inference_npu.py --image_path test_data --model_path yolov8_l.cix

5) The images generated by inference will be saved in the output directory.
oorangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yo
lov8_l$ ls output
npu_1.jpeg npu_ILSVRC2012_val_00004704.JPEG


![p353](img/p353-2.jpg)



![p353](img/p353-3.jpg)


3.44.14.8. onnx_yolov8l_worldv2 Case

This case is used for object detection.
When testing this case, it is necessary to download something from the network.
Before testing, please ensure that the network of the development board is
unobstructed.
1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yolov8l_worldv2
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference. This case is used for object detection.
oorangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detectiononnx_yol
ov8l_worldv2$ python3 inference_onnx.py

3) The images generated by inference will be saved in the output directory.
oorangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detectiononnx_yol
ov8l_worldv2$ ls output
onnx_000000011264.jpg onnx_000000141416.jpg onnx_000000170127.jpg
onnx_000000176799.jpg onnx_000000229659.jpg


![p354](img/p354-2.jpg)


4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference. This case is used for object detection.
oorangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detectiononnx_yol
ov8l_worldv2$ python3 inference_npu.py

5) The images generated by inference will be saved in the output directory.
oorangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detectiononnx_yol
ov8l_worldv2$ ls output
npu_000000011264.jpg npu_000000141416.jpg npu_000000170127.jpg
npu_000000176799.jpg npu_000000229659.jpg


![p354](img/p354-3.jpg)


3.44.14.9. onnx_yolov8_n Case

This case is used for object detection.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yolov8_n
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ov8_n$ python3 inference_onnx.py

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ov8_n$ ls output
onnx_000000007977.jpg onnx_000000008762.jpg


![p355](img/p355-2.jpg)



![p355](img/p355-3.jpg)


4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ov8_n$ python3 inference_npu.py

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ov8_n$ ls output
npu_000000007977.jpg npu_000000008762.jpg


![p356](img/p356-2.jpg)



![p356](img/p356-3.jpg)


3.44.14.10. onnx_yolox_l Case

This case is used for object detection.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yolox_l
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ox_l$ python3 inference_onnx.py --image_path \
test_data/ILSVRC2012_val_00004704.JPEG --onnx_path model/yolox_l.onnx

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ox_l$ ls output
onnx_ILSVRC2012_val_00004704.JPEG


![p357](img/p357-2.jpg)


4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ox_l$ python3 inference_npu.py --image_path \
test_data/ILSVRC2012_val_00004704.JPEG --model_path yolox_l.cix

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ox_l$ ls output
npu_ILSVRC2012_val_00004704.JPEG


![p357](img/p357-3.jpg)

3.44.14.11. onnx_yolox_m Case

This case is used for object detection.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yolox_m
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ox_m$ python3 inference_onnx.py

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ox_m$ ls output
onnx_000000005992.jpg onnx_000000013004.jpg onnx_000000014439.jpg


![p358](img/p358-3.jpg)



![p358](img/p358-2.jpg)



![p359](img/p359-2.jpg)


4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ox_m$ python3 inference_npu.py

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ox_m$ ls output/
npu_000000005992.jpg npu_000000014439.jpg npu_000000013004.jpg


![p359](img/p359-4.jpg)



![p359](img/p359-3.jpg)



![p360](img/p360-2.jpg)


3.44.14.12. onnx_yolox_s Case

This case is used for object detection.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yolox_s
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ox_s$ python3 inference_onnx.py

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ox_s$ ls output
onnx_ILSVRC2012_val_00004704.JPEG


![p361](img/p361-2.jpg)


4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ox_s$ python3 inference_npu.py

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/onnx_yol
ox_s$ ls output
npu_ILSVRC2012_val_00004704.JPEG


![p362](img/p362-2.jpg)


3.44.14.13. torch_centernet_resnet50 Case

This case is used for object detection.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/torch_centernet_resnet50
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/torch_cen
ternet_resnet50$ python3 inference_pt.py

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/torch_cen
ternet_resnet50$ ls output
pt_street.jpg


![p363](img/p363-2.jpg)


4) The command to use NPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/torch_cen
ternet_resnet50$ python3 inference_npu.py

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Object_Detection/torch_cen
ternet_resnet50$ ls output
npu_street.jpg


![p363](img/p363-3.jpg)


### 3.44.15. Testing Method for OCR Models in ComputeVision

Before testing the model, please install the dependency packages according to
the instructions in the section on installing NPU dependencies , otherwise the test will
report errors.

3.44.15.1. onnx_cnn Case

This case is used to recognize text in an image and convert it into a
computer-readable string.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/OCR/onnx_crnn
```


2) The command to use cpu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/OCR/o
nnx_crnn$ python3 inference_onnx.py
......
image_path: test_data/7.jpg
h---iig-hh--f-lly-i-nn-g-- => highflying
image_path: test_data/9.jpg
ss--c--u---t-u---l-a--r--- => scutular
image_path: test_data/1.jpg
t--iir-e--d---n--e--s--s-- => tiredness
image_path: test_data/8.jpg
g----rr-o---s--s--if-yy--- => grossify
image_path: test_data/2.jpg
p----a--y---rr-o-l-l-e-r-- => payroller
image_path: test_data/10.jpg
c---r-i-s-p--e--n--e--d--- => crispened
image_path: test_data/3.jpg
rr-h--iz-oo-p--o--d-i-st-- => rhizopodist
image_path: test_data/4.jpg
tt--hh--e-r--i-a-c--a--s-- => theriacas
image_path: test_data/6.jpg
d-----u---a-l-iis-t-iic--- => dualistic
image_path: test_data/5.jpg
s--e--m--a-n-tticcaal-lyy- => semantically

3) The command to use npu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/OCR/o
nnx_crnn$ python3 inference_npu.py
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
image_path: test_data/7.jpg
h---i-g-hh--f-lly-i-n--g-- => highflying
image_path: test_data/9.jpg
sss-c--u---t-u---l-a--r--- => scutular
image_path: test_data/1.jpg
t--iir-e--d---n--e--s--s-- => tiredness
image_path: test_data/8.jpg
gg----r-o---s--s--iff-y--- => grossify
image_path: test_data/2.jpg
p----a--y---r--o-l-l-e-r-- => payroller
image_path: test_data/10.jpg
c---r-i-s-p--e--n--e--d--- => crispened
image_path: test_data/3.jpg
rr-h--iz-oo-p--o--d-i-stt- => rhizopodist
image_path: test_data/4.jpg
tt--hh--e-r--i-a-c--a--s-- => theriacas
image_path: test_data/6.jpg
dd----u---a-l-i-s-t-iic--- => dualistic
image_path: test_data/5.jpg
ss-e--m--a-n-tticcaal-lyy- => semantically
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success

3.44.15.2. onnx_PP_OCRv4 Case Study

This case is used to recognize text in an image and convert it into a
computer-readable string.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/OCR/onnx_PP_OCRv4
```


2) The command to use cpu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/OCR/onnx_PP_OC
Rv4$ python3 inference_onnx.py
2025-10-17 11:00:11.338772178 [W:onnxruntime:Default, device_discovery.cc:164
DiscoverDevicesForPlatform] GPU device discovery failed: device_discovery.cc:89 ReadFileContents
Failed to open file: "/sys/class/drm/card3/device/vendor"
[[[292.0, 295.0], [335.0, 294.0], [350.0, 852.0], [307.0, 853.0]], (' 土地整治与土壤修复研究中心 ',
0.957057535648346)]
[[[343.0, 298.0], [380.0, 297.0], [389.0, 665.0], [352.0, 666.0]], (' 华南农业大学 - 东图 ',
0.9861801862716675)]
[[[36.0, 409.0], [486.0, 386.0], [489.0, 434.0], [38.0, 457.0]], (' 上海斯格威铂尔大酒店 ',
0.9942368268966675)]
[[[183.0, 453.0], [401.0, 444.0], [403.0, 485.0], [185.0, 494.0]], (' 打浦路 15 号 ',
0.9480958580970764)]
[[[14.0, 501.0], [519.0, 483.0], [521.0, 537.0], [15.0, 555.0]], (' 绿洲仕格维花园公寓 ',
0.9961634874343872)]
[[[73.0, 550.0], [451.0, 539.0], [452.0, 576.0], [74.0, 587.0]], (' 打浦路 2529 35 号 →',
0.975419282913208)]
[[[34.0, 79.0], [440.0, 82.0], [439.0, 174.0], [33.0, 171.0]], (' 纯臻营养护发素 ',
0.9949556589126587)]
[[[31.0, 183.0], [253.0, 183.0], [253.0, 243.0], [31.0, 243.0]], (' 产品信息 / 参数 ',
0.9938035607337952)]
[[[39.0, 258.0], [469.0, 258.0], [469.0, 309.0], [39.0, 309.0]], (' （ 45 元／每公斤， 100 公斤起订 ',
0.981097936630249)]
[[[35.0, 325.0], [410.0, 327.0], [409.0, 382.0], [34.0, 380.0]], (' 每瓶 22 元， 1000 瓶起订） ',
0.999458909034729)]
[[[34.0, 406.0], [435.0, 406.0], [435.0, 454.0], [34.0, 454.0]], (' 【品牌】：代加工方式 /OEMODM',
0.9994497895240784)]
[[[32.0, 477.0], [341.0, 474.0], [341.0, 526.0], [32.0, 528.0]], (' 【品名】：纯臻营养护发素 ',
0.9984856247901917)]
[[[32.0, 549.0], [353.0, 549.0], [353.0, 600.0], [32.0, 600.0]], (' 【产品编号】： YM-X-3011',
0.9997683763504028)]
[[[30.0, 621.0], [263.0, 617.0], [264.0, 668.0], [31.0, 672.0]], (' 【净含量】： 220ml',
0.9565288424491882)]
[[[33.0, 692.0], [365.0, 695.0], [364.0, 743.0], [33.0, 740.0]], (' 【适用人群】：适合所有肤质 ',
0.9993979334831238)]
[[[32.0, 763.0], [499.0, 766.0], [498.0, 816.0], [32.0, 813.0]], (' 【主要成分】：鲸蜡硬脂醇、燕麦 β-
葡聚 ', 0.9533689618110657)]
[[[38.0, 840.0], [407.0, 840.0], [407.0, 884.0], [38.0, 884.0]], (' 糖、椰油酰胺丙基甜菜碱、泛醒 ',
0.9451623558998108)]
[[[525.0, 842.0], [690.0, 842.0], [690.0, 898.0], [525.0, 898.0]], (' （成品包材） ',
0.9980880618095398)]
[[[34.0, 910.0], [522.0, 910.0], [522.0, 957.0], [34.0, 957.0]], (' 【主要功能】：可紧致头发磷层，从
而达到 ', 0.9985362887382507)]
[[[39.0, 983.0], [536.0, 983.0], [536.0, 1027.0], [39.0, 1027.0]], (' 即时持久改善头发光泽的效果，给
干燥的头 ', 0.9993788003921509)]
[[[32.0, 1051.0], [201.0, 1048.0], [202.0, 1104.0], [33.0, 1107.0]], (' 发足够的滋养 ',
0.9753411412239075)]

3) The command to use npu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/OCR/onnx_PP_OC
Rv4$ python3 inference_npu.py
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
[[[292.0, 297.0], [335.0, 295.0], [350.0, 850.0], [307.0, 851.0]], (' 土地整治与土壤修复研究中心 ',
0.976573646068573)]
[[[344.0, 299.0], [381.0, 298.0], [387.0, 662.0], [351.0, 663.0]], (' 华南农业大学 - 东图 ',
0.9912211298942566)]
[[[36.0, 409.0], [486.0, 386.0], [489.0, 434.0], [38.0, 457.0]], (' 上海斯格威铂尔大酒店 ',
0.9929969906806946)]
[[[141.0, 456.0], [403.0, 444.0], [404.0, 483.0], [143.0, 495.0]], ('← 打浦路 15 号 ',
0.862202525138855)]
[[[17.0, 505.0], [519.0, 484.0], [521.0, 535.0], [19.0, 555.0]], (' 绿洲仕格维花园公寓 ',
0.9960622787475586)]
[[[67.0, 550.0], [418.0, 539.0], [420.0, 578.0], [68.0, 590.0]], (' 打浦路 25 29 35 号 ',
0.9729113578796387)]
[[[34.0, 78.0], [442.0, 80.0], [441.0, 174.0], [33.0, 171.0]], (' 纯臻营养护发素 ',
0.9860424399375916)]
[[[30.0, 181.0], [255.0, 181.0], [255.0, 244.0], [30.0, 244.0]], (' 产品信息 / 参数 ',
0.949313759803772)]
[[[39.0, 258.0], [478.0, 258.0], [478.0, 309.0], [39.0, 309.0]], (' （ 45 元／每公斤、 100 公斤起订） ',
0.9828777313232422)]
[[[36.0, 321.0], [411.0, 325.0], [411.0, 384.0], [35.0, 380.0]], (' 每瓶 22 元、 1000 瓶起订） ',
0.9913207292556763)]
[[[37.0, 406.0], [432.0, 406.0], [432.0, 450.0], [37.0, 450.0]], (' 【品牌】：代加工方式 /OEM ODM',
0.9849441051483154)]
[[[31.0, 475.0], [342.0, 472.0], [342.0, 527.0], [31.0, 530.0]], (' 【品名】：纯臻营养护发素 ',
0.9962107539176941)]
[[[593.0, 539.0], [623.0, 539.0], [623.0, 700.0], [593.0, 700.0]], ('ODM OEM',
0.9357462525367737)]
[[[31.0, 549.0], [353.0, 546.0], [353.0, 599.0], [31.0, 601.0]], (' 【产品编号】： YM-X-3011',
0.9970366358757019)]
[[[29.0, 620.0], [264.0, 617.0], [264.0, 668.0], [30.0, 671.0]], (' 【净含量】： 220ml',
0.9971547722816467)]
[[[33.0, 691.0], [367.0, 694.0], [367.0, 742.0], [33.0, 739.0]], (' 【适用人君】：适合所有肤质 ',
0.9611490964889526)]
[[[33.0, 764.0], [497.0, 767.0], [497.0, 813.0], [33.0, 811.0]], (' 【主要成分】：鲸蜡硬脂醇、燕麦 -
葡聚 ', 0.9434943795204163)]
[[[37.0, 839.0], [409.0, 839.0], [409.0, 886.0], [37.0, 886.0]], (' 糖、椰油酰胺丙基甜菜碱、泛醒 ',
0.9171066880226135)]
[[[526.0, 843.0], [689.0, 843.0], [689.0, 896.0], [526.0, 896.0]], (' （成品色材） ',
0.8261211514472961)]
[[[33.0, 908.0], [522.0, 910.0], [522.0, 957.0], [33.0, 955.0]], (' 【主要功能】：可紧致头发磷层，从
而达到 ', 0.9950319528579712)]
[[[39.0, 983.0], [536.0, 983.0], [536.0, 1027.0], [39.0, 1027.0]], (' 即时持久改善头发光泽的效果，给
干燥的头 ', 0.9946616291999817)]
[[[34.0, 1051.0], [201.0, 1051.0], [201.0, 1103.0], [34.0, 1103.0]], (' 发定够的滋养 ',
0.9353836178779602)]
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success

### 3.44.16. Testing Method for Pose_Estimation Class Models in

ComputeVision
Before testing the model, please install the dependency packages according to
the instructions in the section on installing NPU dependencies , otherwise the test will
report errors.
3.44.16.1. onnx_handpose Case

The purpose of this case is to accurately identify and locate the human hand from
images or videos, and infer the spatial position and posture of key joints in the hand.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Pose_Estimation/onnx_handpose
```


2) The command to use CPU for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Pose_Estimation/onnx_handpos
e$ python3 inference_onnx.py

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Pose_Estimation/onnx_handpos
e$ ls output
onnx_image_2021-02-04_20-06-04.jpg


![p370](img/p370-2.jpg)


4) The command to use npu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Pose_Estimation/onnx_handpos
e$ python3 inference_npu.py
5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Pose_Estimation/onnx_handpos
e$ ls output
npu_image_2021-02-04_20-06-04.jpg


![p371](img/p371-2.jpg)


3.44.16.2. onnx_rnet_pose Case

The purpose of this case is to perform human pose estimation.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Pose_Estimation/onnx_hrnet_pose
```


2) The command to use cpu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Pose_Estimation/on
nx_hrnet_pose$ python3 inference_onnx.py


![p372](img/p372-2.jpg)


If the above error occurs during testing, please reinstall the dependency
package according to the instructions in the section on installing NPU dependencies .

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Pose_Estimation/onnx_hrne
t_pose$ ls output
onnx_1.jpg


![p372](img/p372-3.jpg)


4) The command to use npu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Pose_Estimation/on
nx_hrnet_pose$ python3 inference_npu.py

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Pose_Estimation/on
nx_hrnet_pose$ ls output
npu_1.jpg


![p373](img/p373-2.jpg)


3.44.16.3. onnx_pose Case

The purpose of this case is to detect real-time key points of multiple people's bodies,
hands, and faces from a single image or video, and construct a complete posture skeleton
for each person.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Pose_Estimation/onnx_openpose
```


2) The command to use cpu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Pose_Estimation/on
nx_openpose$ python3 inference_onnx.py --image_path test_data

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Pose_Estimation/onnx_ope
npose$ ls output
onnx_1.jpeg onnx_2.jpeg


![p374](img/p374-2.jpg)



![p374](img/p374-3.jpg)


4) The command to use npu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Pose_Estimation/on
nx_openpose$ python3 inference_npu.py --image_path test_data

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Pose_Estimation/on
nx_openpose$ ls output
npu_1.jpeg npu_2.jpeg


![p375](img/p375-2.jpg)



![p375](img/p375-3.jpg)


3.44.16.4. onnx_yolov8s_pose Case

This case achieves real-time human pose estimation, which can quickly locate the
human body in the image and mark the joint points.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Pose_Estimation/onnx_yolov8s_pose
```


2) The command to use cpu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Pose_Estimation/on
nx_yolov8s_pose$ python3 inference_onnx.py

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Pose_Estimation/on
nx_yolov8s_pose$ ls output
onnx_1.png onnx_2.jpeg


![p376](img/p376-2.jpg)



![p376](img/p376-3.jpg)


4) The command to use npu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Pose_Estimation/on
nx_yolov8s_pose$ python3 inference_npu.py

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Pose_Estimation/on
nx_yolov8s_pose$ ls output
npu_1.png npu_2.jpeg


![p376](img/p376-4.jpg)



![p376](img/p376-5.jpg)


### 3.44.17. Testing Method for Semantic_Segmentation Class Models in

ComputeVision
Before testing the model, please install the dependency packages according to
the instructions in the section on installing NPU dependencies , otherwise the test will
report errors.

3.44.17.1. onnx_BiSeNet Case

This case achieves pixel level precise segmentation of facial components such as
eyes, nose, mouth, and contours.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segmentation/onnx_BiSeNet
```


2) The command to use cpu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_BiSeNet$ python3 inference_onnx.py

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_BiSeNet$ ls output
onnx_1319.jpg onnx_1333.jpg onnx_1.jpg onnx_2095.jpg onnx_2125.jpg


![p377](img/p377-2.jpg)



![p377](img/p377-3.jpg)



![p377](img/p377-4.jpg)



![p377](img/p377-5.jpg)



![p377](img/p377-6.jpg)


4) The command to use npu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_BiSeNet$ python3 inference_npu.py
5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_BiSeNet$ ls output
npu_1319.jpg npu_1.jpg npu_2125.jpg npu_1333.jpg npu_2095.jpg


![p378](img/p378-2.jpg)



![p378](img/p378-3.jpg)



![p378](img/p378-4.jpg)



![p378](img/p378-5.jpg)



![p378](img/p378-6.jpg)


3.44.17.2. onnx_deeplab_v3

DeepLab V3 is a semantic segmentation model based on deep learning, mainly used
to solve pixel level classification problems of multi-scale objects in images. Its core
function is to achieve high-precision pixel level semantic segmentation through
innovative technology.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segmentation/onnx_deeplab_v3
```


2) The command to use cpu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_deeplab_v3$ python3 inference_onnx.py --image_path test_data \
--onnx_path model/deeplabv3_resnet50.onnx

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_deeplab_v3$ ls output
onnx_ILSVRC2012_val_00004704.JPEG


![p379](img/p379-2.jpg)


4) The command to use npu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_deeplab_v3$ python3 inference_npu.py --image_path test_data \
--model_path deeplab_v3.cix

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_deeplab_v3$ ls output
npu_ILSVRC2012_val_00004704.JPEG


![p379](img/p379-3.jpg)


3.44.17.3. onnx_deplabv3_plus Case

DeepLabV3+ is a semantic segmentation model based on encoder decoder
architecture, which achieves pixel level accurate segmentation through dilated
convolution and multi-scale feature fusion technology, especially in complex scenes such
as autonomous driving and medical imaging.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segmentation/onnx_deeplabv3_plus
```


2) The command to use cpu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_deeplabv3_plus$ python3 inference_onnx.py --image_path test_data \
--onnx_path model/deeplabv3plus.onnx

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_deeplabv3_plus$ ls output
onnx_bus.jpg onnx_ILSVRC2012_val_00004704.JPEG
onnx_ILSVRC2012_val_00037133.JPEG onnx_ILSVRC2012_val_00045790.JPEG


![p380](img/p380-2.jpg)



![p381](img/p381-2.jpg)



![p381](img/p381-3.jpg)



![p381](img/p381-4.jpg)


4) The command to use npu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_deeplabv3_plus$ python3 inference_npu.py --image_path test_data \
--model_path deeplabv3plus.cix

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_deeplabv3_plus$ ls output
npu_bus.jpg npu_ILSVRC2012_val_00045790.JPEG
npu_ILSVRC2012_val_00004704.JPEG npu_ILSVRC2012_val_00037133.JPEG


![p382](img/p382-2.jpg)



![p382](img/p382-3.jpg)



![p383](img/p383-2.jpg)



![p383](img/p383-3.jpg)


3.44.17.4. onnx_duc Case

The DUC model achieves finer image semantic segmentation through learnable
dense upsampling and mixed dilated convolution techniques, particularly adept at
restoring details and segmenting multi-scale targets.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segmentation/onnx_duc
```

2) The command to use cpu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_duc$ python3 inference_onnx.py --image_path test_data \
--onnx_path model/duc.onnx

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_duc$ ls output
onnx_city.png


![p384](img/p384-2.jpg)


4) The command to use npu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_duc$ python3 inference_npu.py --image_path test_data \
--model_path duc.cix

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_duc$ ls output
npu_city.png


![p385](img/p385-2.jpg)


3.44.17.5. onnx_fcc_resnet50 case study

The core function of this case is to achieve efficient and accurate pixel level semantic
segmentation through the combination of fully convolutional network (FCN) and
ResNet50 backbone network.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segmentation/onnx_fcn_resnet50
```


2) The command to use cpu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_fcn_resnet50$ python3 inference_onnx.py --image_path test_data \
--onnx_path model/fcn_resnet50.onnx

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_fcn_resnet50$ ls output
onnx_1.png


![p386](img/p386-2.jpg)


4) The command to use npu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_fcn_resnet50$ python3 inference_npu.py --image_path test_data \
--model_path fcn_resnet50.cix

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_fcn_resnet50$ ls output
npu_1.png


![p386](img/p386-3.jpg)


3.44.17.6. onnx_pphumanseg Case

The PPHumanSeg model is specifically designed for high-precision real-time portrait
segmentation, capable of accurately separating people from backgrounds in images or
videos.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segmentation/onnx_pphumanseg
```


2) The command to use cpu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_pphumanseg$ python3 inference_onnx.py

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_pphumanseg$ ls output
onnx_000000000785.jpg onnx_000000009448.jpg onnx_000000017905.jpg
onnx_000000021604.jpg onnx_000000000872.jpg onnx_000000011051.jpg
onnx_000000020333.jpg onnx_000000021879.jpg onnx_000000001296.jpg
onnx_000000016598.jpg onnx_000000021167.jpg


![p387](img/p387-2.jpg)


4) The command to use npu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_pphumanseg$ python3 inference_npu.py

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_pphumanseg$ ls output
npu_000000000785.jpg npu_000000001296.jpg npu_000000011051.jpg
npu_000000017905.jpg npu_000000021167.jpg npu_000000021879.jpg
npu_000000000872.jpg npu_000000009448.jpg npu_000000016598.jpg
npu_000000020333.jpg npu_000000021604.jpg


![p388](img/p388-2.jpg)


3.44.17.7. onnx_load_degmentation Case

In this case, the pixel level semantic segmentation technology is used to identify the
driving areas (such as lanes and sidewalks) and obstacles in images or videos, so as to
provide the auto drive system with an environment awareness basis.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segmentation/onnx_road_segmentation
```


2) The command to use cpu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_road_segmentation$ python3 inference_onnx.py
3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_road_segmentation$ ls output
onnx_2.png


![p389](img/p389-2.jpg)


4) The command to use npu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_road_segmentation$ python3 inference_npu.py

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_road_segmentation$ ls output
npu_2.png


![p390](img/p390-2.jpg)


3.44.17.8. onnx_sam2_1_tiny Case

The role of SAM2 (Segment Anything Model 2) model is to achieve universal zero
sample image segmentation, which can quickly segment any object in the image based on
various prompts.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segmentation/onnx_sam2_1_tiny
```


2) The command to use cpu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_sam2_1_tiny$ python3 inference_onnx.py

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_sam2_1_tiny$ ls output
onnx_0truck.jpg


![p391](img/p391-2.jpg)


4) The command to use npu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_sam2_1_tiny$ python3 inference_npu.py

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_sam2_1_tiny$ ls output
npu_0truck.jpg


![p391](img/p391-3.jpg)


3.44.17.9. onnx_u2net Case

This case can accurately separate the foreground and background in an image, and is
suitable for tasks such as document photo extraction and portrait cutout.
1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segmentation/onnx_u2net
```


2) The command to use cpu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_u2net$ python3 inference_onnx.py

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_u2net$ ls output
onnx_000000000785.jpg onnx_000000000872.jpg onnx_000000011051.jpg
onnx_000000020333.jpg


![p392](img/p392-5.jpg)



![p392](img/p392-2.jpg)



![p392](img/p392-4.jpg)


4) The command to use npu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_u2net$ python3 inference_npu.py

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_u2net$ ls output
npu_000000000785.jpg npu_000000000872.jpg npu_000000011051.jpg
npu_000000020333.jpg


![p393](img/p393-5.jpg)



![p393](img/p393-2.jpg)



![p393](img/p393-4.jpg)


3.44.17.10. nnx_yolov8_segmentation case

The role of the YOLOv8-segmentation model is to perform instance segmentation
while performing real-time object detection. It can simultaneously recognize multiple
objects in an image, locate their positions, and generate pixel level accurate masks.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segmentation/onnx_yolov8_segmentation
```


2) The command to use cpu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_yolov8_segmentation$ python3 inference_onnx.py --image_path \
test_data --onnx_path model/yolov8l_seg.onnx

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_yolov8_segmentation$ ls output
onnx_1.jpeg onnx_2.jpeg


![p394](img/p394-2.jpg)



![p394](img/p394-3.jpg)


4) The command to use npu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_yolov8_segmentation$ python3 inference_npu.py --image_path \
test_data --model_path yolov8l_seg.cix

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/onnx_yolov8_segmentation$ ls output
npu_1.jpeg npu_2.jpeg


![p395](img/p395-2.jpg)



![p395](img/p395-3.jpg)


3.44.17.11. torch_fast_scnn case study

This case is mainly applied in scenarios that require fast processing of
high-resolution images, such as real-time recognition of roads, pedestrians, and obstacles
by vehicles.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segmentation/torch_fast_scnn
```


2) The command to use cpu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/torch_fast_scnn$ python3 inference_pt.py

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/torch_fast_scnn$ ls output
torch_frankfurt_000001_058914_leftImg8bit.png


![p396](img/p396-2.jpg)


4) The command to use npu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/torch_fast_scnn$ python3 inference_npu.py

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Semantic_Segment
ation/torch_fast_scnn$ ls output
npu_frankfurt_000001_058914_leftImg8bit.png


![p397](img/p397-2.jpg)


### 3.44.18. Testing Method for Super_Resolution Class Models in

ComputeVision
Before testing the model, please install the dependency packages according to
the instructions in the section on installing NPU dependencies , otherwise the test will
report errors.

3.44.18.1. onnx_real_ eskan Case

The core function of the Real ESRGAN model is to efficiently enlarge and restore
low resolution, blurry, or noisy images into high-resolution, detail rich super-resolution
images.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Super_Resolution/onnx_real_esrgan
```


2) The command to use cpu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Super_Resolution/o
nnx_real_esrgan$ python3 inference_onnx.py


![p398](img/p398-2.jpg)


3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Super_Resolution/o
nnx_real_esrgan$ ls output
onnx_1.png


![p398](img/p398-3.jpg)


4) The command to use npu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Super_Resolution/o
nnx_real_esrgan$ python3 inference_npu.py


![p399](img/p399-2.jpg)


5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Super_Resolution/o
nnx_real_esrgan$ ls output
npu_1.png


![p399](img/p399-3.jpg)


3.44.18.2. onnx_super_resolution Case

The core function of the Super Resolution model is to enlarge and reconstruct low
resolution images into high-resolution images, while intelligently supplementing details
to enhance their clarity and visual quality.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Super_Resolution/onnx_super_resolution
```

2) The command to use cpu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Super_Resolution/o
nnx_super_resolution$ python3 inference_onnx.py


![p400](img/p400-2.jpg)


3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Super_Resolution/o
nnx_super_resolution$ ls output
onnx_1.png


![p400](img/p400-3.jpg)


4) The command to use npu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Super_Resolution/o
nnx_super_resolution$ python3 inference_npu.py


![p401](img/p401-2.jpg)


5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Super_Resolution/o
nnx_super_resolution$ ls output
npu_1.png


![p401](img/p401-3.jpg)


3.44.18.3. onnx_vdsr Case

The VDSR model is a super-resolution tool based on deep residual learning, which
achieves precise image enlargement and clarity by specifically learning and completing
high-frequency details missing from the image.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Super_Resolution/onnx_vdsr
```

2) The command to use cpu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Super_Resolution/o
nnx_vdsr$ python3 inference_onnx.py --image_path test_data --onnx_path \
model/vdsr.onnx

3) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Super_Resolution/o
nnx_vdsr$ ls output
onnx_butterfly.png


![p402](img/p402-2.jpg)


4) The command to use npu for inference is as follows, using images from the test_data
folder for inference.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Super_Resolution/onnx_vds
r$ python3 inference_npu.py --image_path test_data --model_path vdsr.cix

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/ComputeVision/Super_Resolution/o
nnx_vdsr$ ls output
npu_butterfly.png


![p403](img/p403-2.jpg)


### 3.44.19. Testing Method for Image_to-Text Class Models in

Generative_AI
Before testing the model, please install the dependency packages according to
the instructions in the section on installing NPU dependencies , otherwise the test will
report errors.

3.44.19.1. onnx_Chinese_clip Case

This case uses the Chinese Clip model to achieve zero sample image classification
through image text similarity comparison.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/Generative_AI/Image_to_Text/onnx_Chinese_clip
```


2) The command to use cpu for inference is as follows, using images from the test_data
folder for inference.
a. The test image is shown below:


![p403](img/p403-3.jpg)



![p403](img/p403-4.jpg)



![p403](img/p403-5.jpg)


b. The inference command is shown below. From the inference results, it can be
seen that the Chinese Clip model successfully performed the zero sample image
classification task and accurately identified dogs, birds, and humans.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/Generative_AI/Image_to_Text/onnx
_Chinese_clip$ python3 inference_onnx.py
......
[[3.5125061e-04 9.9964654e-01 2.1585195e-06]]
test_data/000000464522.jpg, max similarity: a photo of dog
[[6.3615758e-04 2.7972148e-05 9.9933583e-01]]
test_data/000000032811.jpg, max similarity: a photo of bird
[[9.9957913e-01 1.3750832e-04 2.8339899e-04]]
test_data/000000010698.jpg, max similarity: a photo of person

3) The command to use npu for inference is as follows, using images from the test_data
folder for inference.
a. The test image is shown below:


![p404](img/p404-2.jpg)



![p404](img/p404-3.jpg)



![p404](img/p404-4.jpg)


b. The inference command is shown below. From the inference results, it can be
seen that the Chinese Clip model successfully performed the zero sample image
classification task and accurately identified dogs, birds, and humans.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/Generative_AI/Image_to_Text/onnx
_Chinese_clip$ python3 inference_npu.py
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
text model inference time: 1.7161390179999216
text model inference time: 1.7164239400001406
text model inference time: 1.716203575999998
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success
img model inference time: 0.1951893640000435
[[8.2346890e-03 9.9175876e-01 6.4804940e-06]]
test_data/000000464522.jpg, max similarity: a photo of dog
img model inference time: 0.19562121099988872
[[3.7677730e-03 3.8641367e-05 9.9619353e-01]]
test_data/000000032811.jpg, max similarity: a photo of bird
img model inference time: 0.19573309800011884
[[9.9982256e-01 2.1060037e-05 1.5642979e-04]]
test_data/000000010698.jpg, max similarity: a photo of person
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success

3.44.19.2. onnx_clip Case

This case uses the Clip model to achieve zero sample image classification through
image text similarity comparison.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/Generative_AI/Image_to_Text/onnx_clip
```


2) The command to use cpu for inference is as follows, using images from the test_data
folder for inference.
a. The test image is shown below:


![p406](img/p406-2.jpg)



![p406](img/p406-3.jpg)



![p406](img/p406-4.jpg)


b. The inference command is shown below. From the inference results, it can be
seen that the Chinese Clip model successfully performed the zero sample image
classification task and accurately identified dogs, birds, and humans.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/Generative_AI/Image_to_Text/onnx
_clip$ python3 inference_onnx.py
......
[[0.03632408 0.9605712 0.00310469]]
test_data/000000464522.jpg, max similarity: a dog
[[0.03074878 0.00429745 0.96495384]]
test_data/000000032811.jpg, max similarity: a bird
[[0.8280963 0.08798875 0.08391494]]
test_data/000000010698.jpg, max similarity: a person

3) The command to use npu for inference is as follows, using images from the test_data
folder for inference.
a. The test image is shown below:


![p406](img/p406-5.jpg)



![p406](img/p406-6.jpg)



![p406](img/p406-7.jpg)


b. The inference command is shown below. From the inference results, it can be
seen that the Chinese Clip model successfully performed the zero sample image
classification task and accurately identified dogs, birds, and humans.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/Generative_AI/Image_to_Text/onnx
_clip$ python3 inference_npu.py
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
[[0.02777621 0.9682566 0.00396715]]
test_data/000000464522.jpg, max similarity: a dog
[[0.09763492 0.00929287 0.89307225]]
test_data/000000032811.jpg, max similarity: a bird
[[0.8495277 0.08247717 0.06799505]]
test_data/000000010698.jpg, max similarity: a person
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success

3.44.19.3. onnx_siglip-so400m-patch14-384 Case

This case uses the SigLIP model for zero sample classification of images.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/Generative_AI/Image_to_Text/onnx_siglip-so400m-patch14-384
```


2) The command to use cpu for inference is as follows, using images from the test_data
folder for inference
a. The test image is shown below:


![p408](img/p408-2.jpg)


b. The inference command is shown below. From the inference result, it can be
seen that the model accurately identifies two cats in the picture.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/Generative_AI/Image_to_Text/onnx
_siglip-so400m-patch14-384$ python3 inference_onnx.py
......
40.5% that image 0 is 'a photo of 2 cats'
0.0% that image 0 is 'a photo of 2 dogs'
0.1% that image 0 is 'a photo of cats bird cat monkeys'

3) The command to use npu for inference is as follows, using images from the test_data
folder for inference.
a. The test image is shown below:


![p408](img/p408-3.jpg)


b. The inference command is shown below. From the inference result, it can be
seen that the model accurately identifies two cats in the picture.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/Generative_AI/Image_to_Text/onnx
_siglip-so400m-patch14-384$ python3 inference_npu.py
......
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
43.8% that image 0 is 'a photo of 2 cats'
0.0% that image 0 is 'a photo of 2 dogs'
0.0% that image 0 is 'a photo of cats bird cat monkeys'
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success

### 3.44.20. Testing Method for Text_Image_Search Class Models in

Generative_AI
Before testing the model, please install the dependency packages according to
the instructions in the section on installing NPU dependencies , otherwise the test will
report errors.

3.44.20.1. onnx_bge_small_zh Case

Bge-small-zh is a text embedding model specifically optimized for Chinese language,
mainly used to enhance the retrieval capability of large language models.

1) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/Generative_AI/Text_Image_Search/onnx_bge_small_zh
```


2) The command to use cpu for inference is shown below. From the output, the model
accurately identifies machine learning and matches the query content perfectly.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/Generative_AI/Text_Image_Search/
onnx_bge_small_zh$ python3 inference_onnx.py
......
0.80433875
0.55985427
0.36508304
0.432817
0
查询 : [' 什么是机器学习？ ']
最相似的文档 : 这是一篇关于机器学习的文章。

3) The command to use npu for inference is shown below. From the output, the model
accurately identifies machine learning and matches the query content perfectly.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/Generative_AI/Text_Image_Search/
onnx_bge_small_zh$ python3 inference_npu.py
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 3.
Output tensor count is 2.
npu: noe_create_job success
0.8170229
0.54274976
0.3478698
0.41017905
0
查询 : [' 什么是机器学习？ ']
最相似的文档 : 这是一篇关于机器学习的文章。
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success

### 3.44.21. Testing Method for Text_to_Image Class Models in

Generative_AI
Before testing the model, please install the dependency packages according to
the instructions in the section on installing NPU dependencies , otherwise the test will
report errors.

3.44.21.1. onnx_sdxl-turbo Case

SDXL-TurboCase: Implemented a fast text and image system.

1) If it is a development board with 16GB of memory, please first add 16GB of swap
memory according to the instructions in the section on setting up swap memory .
Otherwise, the inference process may exit due to insufficient memory.

2) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/Generative_AI/Text_to_Image/onnx_sdxl-turbo
```

3) The command to use cpu for inference is as follows:
a. The default prompt word in the code is shown below, and the inference script
will automatically use this prompt word to generate the corresponding image
when running.
A cinematic shot of a baby racoon wearing an intricate italian priest robe.
中文翻译：一个穿着精美意大利牧师袍的小浣熊的电影镜头。
b. 推理命令如下所示：
orangepi@orangepi:~/ai_model_hub_25_Q3/models/Generative_AI/Text_to_Image/onnx
_sdxl-turbo$ python3 inference_onnx.py
......
1it [00:17, 17.06s/it]
SD time : 72.16759014129639

4) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/Generative_AI/Text_to_Image/onnx
_sdxl-turbo$ ls output
onnx_image_sdxl_turbo.png


![p411](img/p411-2.jpg)


5) The command to use npu for inference is as follows:
a. The default prompt word in the code is shown below, and the inference script
will automatically use this prompt word to generate the corresponding image
when running.
A cinematic shot of a baby racoon wearing an intricate italian priest robe.
中文翻译：一个穿着精美意大利牧师袍的小浣熊的电影镜头。
b. The inference command is as follows:
orangepi@orangepi:~/ai_model_hub_25_Q3/models/Generative_AI/Text_to_Image/onnx
_sdxl-turbo$ python3 inference_npu.py
......
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 15.
npu: noe_create_job success
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 35.
npu: noe_create_job success
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success
0it [00:00, ?it/s]npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success
1it [00:29, 29.76s/it]
npu: noe_init_context success
npu: noe_load_graph success
Input tensor count is 1.
Output tensor count is 1.
npu: noe_create_job success
npu: noe_clean_job success
npu: noe_unload_graph success
npu: noe_deinit_context success
SD time : 34.340121269226074

6) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/Generative_AI/Text_to_Image/onnx
_sdxl-turbo$ ls output
npu_image_sdxl_turbo.png


![p413](img/p413-2.jpg)


3.44.21.2. onnx_stable_diffusion_v1_4 Case

The Stable Diffusion v1.4 model is capable of generating high-quality realistic
images based on textual descriptions.

1) If it is a development board with 16GB of memory, please first add 16GB of swap
memory according to the instructions in the section on setting up swap memory .
Otherwise, the inference process may exit due to insufficient memory.

2) Enter the folder where the case is located.

```console
orangepi@orangepi:~$ cd \
ai_model_hub_25_Q3/models/Generative_AI/Text_to_Image/onnx_stable_diffusion_v1_4
```


3) The command to use cpu for inference is as follows:
orangepi@orangepi:~/ai_model_hub_25_Q3/models/Generative_AI/Text_to_Image/onnx
_stable_diffusion_v1_4$ python3 inference_onnx.py

4) Please enter the prompt text after please input prompt text: and press enter to start
generating images. After completing the reasoning, enter quit to exit the program. 在
please input prompt text:
please input prompt text: "A beautiful sunset over mountains"
using unified predictor-corrector with order 1 (solver type: B(h))
using corrector
using unified predictor-corrector with order 2 (solver type: B(h))
using corrector
using unified predictor-corrector with order 2 (solver type: B(h))
using corrector
using unified predictor-corrector with order 2 (solver type: B(h))
using corrector
using unified predictor-corrector with order 2 (solver type: B(h))
using corrector
using unified predictor-corrector with order 2 (solver type: B(h))
using corrector
using unified predictor-corrector with order 2 (solver type: B(h))
using corrector
do not run corrector at the last step
using unified predictor-corrector with order 1 (solver type: B(h))
Decoder:
SD time : 192.9486985206604

5) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/Generative_AI/Text_to_Image/onnx
_stable_diffusion_v1_4$ ls output
onnx_draw_8.png


![p414](img/p414-2.jpg)


6) The command to use npu for inference is as follows:
orangepi@orangepi:~/ai_model_hub_25_Q3/models/Generative_AI/Text_to_Image/onnx
_stable_diffusion_v1_4$ python3 inference_npu.py

7) Please enter the prompt text after please input prompt text: and press enter to start
generating images. After completing the reasoning, enter quit to exit the program. 在
please input prompt text:
please input prompt text: "A beautiful sunset over mountains"
npu: noe_init_context success
......
using unified predictor-corrector with order 1 (solver type: B(h))
using corrector
npu: noe_create_job success
npu: noe_clean_job success
using unified predictor-corrector with order 2 (solver type: B(h))
using corrector
npu: noe_create_job success
npu: noe_clean_job success
using unified predictor-corrector with order 2 (solver type: B(h))
using corrector
npu: noe_create_job success
npu: noe_clean_job success
using unified predictor-corrector with order 2 (solver type: B(h))
using corrector
npu: noe_create_job success
npu: noe_clean_job success
using unified predictor-corrector with order 2 (solver type: B(h))
using corrector
npu: noe_create_job success
npu: noe_clean_job success
using unified predictor-corrector with order 2 (solver type: B(h))
using corrector
npu: noe_create_job success
npu: noe_clean_job success
using unified predictor-corrector with order 2 (solver type: B(h))
using corrector
......
using unified predictor-corrector with order 1 (solver type: B(h))
Decoder:
......
SD time : 20.12542724609375
please input prompt text: quit
Exit stable diffusion.

8) The images generated by inference will be saved in the output directory.
orangepi@orangepi:~/ai_model_hub_25_Q3/models/Generative_AI/Text_to_Image/onnx
_stable_diffusion_v1_4$ ls output
npu_draw_8.png


![p416](img/p416-2.jpg)

