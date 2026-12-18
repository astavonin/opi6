# 3.45. Usage of NOE SDK


### 3.45.1. Application Method for NOE SDK

The NOE SDK is an NPU software toolkit provided by this chip for developers. Here,
we mainly use the NOE compiler inside to compile models. At present, the NOE SDK for
this chip has not been publicly released and needs to be obtained through the Early Bird
Program. The specific steps are as follows:

1) Open the following website:
https://earlybird.cixtech.com
2) Then fill in the relevant information according to the prompts.


![p417](img/p417-2.jpg)


3) Then click agree and create an account .

4) After the review is approved, you will receive an email containing a download link,
which roughly reads as follows:


![p417](img/p417-3.jpg)


5) Click on the download link to download the NOE SDK. The downloaded compressed
file is shown below. When writing the manual, the latest version of the NOE SDK is
25_q3 .
cix_noe_sdk_25_q3_release.tar.gz

### 3.45.2. Installation Method of NOE SDK

Note that all the following operations are run on an X86_64 computer, not on
the development board.
2) Please download the compressed file of NOE SDK first. For specific instructions,
please refer to the section on application methods of NOE SDK .

3) The NOE compiler provided in the NOE SDK —— CixBuilder, has the following
runtime environment requirements:
a. Linux operating system with X86_64 architecture;
b. GNU libc version 2.17 or above;
c. Only supports Python3.10 runtime environment.

4) Here we choose the Ubuntu22.04.5 operating system with X86_64 for demonstration.
Please ensure that other versions of Linux systems meet the above requirements.
a. The installation image download address for Ubuntu 22.04 amd64 version is:
https://mirrors.tuna.tsinghua.edu.cn/ubuntu-releases/22.04/ubuntu-22.04.5-desktop-amd64.iso
或者
https://repo.huaweicloud.com/ubuntu-releases/22.04/ubuntu-22.04.5-desktop-amd64.iso
b. The version of Ubuntu 22.04 GNU libc is as follows, meeting the requirements
of GNU libc version 2.17 or above.

```console
test@test:~$ ldd --version | grep GLIBC
ldd (Ubuntu GLIBC 2.35-0ubuntu3.11) 2.35
```

c. The default Python 3 version for Ubuntu 22.04 is 3.10.12 , which meets the
above requirements. If you are using a different version of Linux system and the
default Python version is not Python3.10, you can refer to the instructions in the
section on installing Anaconda to create an isolated Python3.10 virtual
environment using conda.

```console
test@test:~$ python3 -V
Python 3.10.12
```


5) Upload the downloaded cix_noe_sdk_25_q3_release.tar.gz to the Ubuntu system.

6) Use the following command to decompress cix_noe_sdk_25_q3_release.tar.gz .

```console
test@test:~$ tar -zxf cix_noe_sdk_25_q3_release.tar.gz
```


7) The files included after decompression are shown below. The two deb packages,
cix-npu-driver and cix-noe-umd , are pre installed by default in the Linux image of the
development board and do not need to be reinstalled. Here we mainly use the whl
package CixBuilder, which is only available in x86_64 version.

```console
test@test:~$ ls cix_noe_sdk_25_q3_release
CixBuilder-6.1.3407.2-cp310-none-linux_x86_64.whl
cix-npu-driver_2.0.1_arm64.deb
npu_sdk_last_manifest_list.xml
cix-noe-umd_2.0.2_arm64.deb
env_setup.sh
requirements.txt
```


8) Install Python dependency packages.
a. The requirements.txt file needs to be modified before it can be installed properly.
The modified requirements. txt file is shown below. Please save the following
content to the requirements. txt file.

```console
test@test:~/cix_noe_sdk_25_q3_release$ vim requirements.txt
absl-py==2.2.2
astunparse==1.6.3
attrs==25.3.0
certifi==2025.4.26
charset-normalizer==3.4.2
clang==20.1.0
cloudpickle==3.1.1
contourpy==1.3.2
cycler==0.12.1
decorator==5.2.1
editdistance==0.8.1
filelock==3.18.0
flatbuffers==25.2.10
fonttools==4.58.0
fsspec==2025.3.2
future==1.0.0
google-pasta==0.2.0
grpcio==1.72.0
h5py==3.13.0
idna==3.10
Jinja2==3.1.6
keras==2.14.0
kiwisolver==1.4.8
libclang==18.1.1
Markdown==3.8
markdown-it-py==3.0.0
MarkupSafe==3.0.2
matplotlib==3.10.3
mdurl==0.1.2
ml-dtypes==0.2.0
mpmath==1.3.0
namex==0.0.9
networkx==3.4.2
numpy==1.24.3
nvidia-cublas-cu12==12.6.4.1
nvidia-cuda-cupti-cu12==12.6.80
nvidia-cuda-nvrtc-cu12==12.6.77
nvidia-cuda-runtime-cu12==12.6.77
nvidia-cudnn-cu12==9.5.1.17
nvidia-cufft-cu12==11.3.0.4
nvidia-cufile-cu12==1.11.1.6
nvidia-curand-cu12==10.3.7.77
nvidia-cusolver-cu12==11.7.1.2
nvidia-cusparse-cu12==12.5.4.2
nvidia-cusparselt-cu12==0.6.3
nvidia-nccl-cu12==2.26.2
nvidia-nvjitlink-cu12==12.6.85
nvidia-nvtx-cu12==12.6.77
onnx==1.17.0
onnxoptimizer==0.3.13
onnxsim==0.4.36
opencv-python==4.11.0.86
opt_einsum==3.4.0
packaging==25.0
pillow==11.2.1
protobuf==3.20.3
psutil==7.0.0
pyfma==0.1.6
Pygments==2.19.1
pyparsing==3.2.3
python-dateutil==2.9.0.post0
PyYAML==6.0.2
requests==2.32.3
scipy==1.15.3
setuptools==80.4.0
six==1.17.0
sympy==1.14.0
synr==0.6.0
tensorboard==2.14.0
tensorboard-data-server==0.7.2
tensorflow==2.14.0
tensorflow-io-gcs-filesystem==0.37.1
termcolor==3.1.0
torch==2.7.0
torchvision==0.22.0
tornado==6.4.2
tqdm==4.67.1
triton==3.3.0
urllib3==2.4.0
Werkzeug==3.1.3
wheel==0.46.1
wrapt==1.14
pandas
```

b. The command to install dependency packages is as follows:

```console
test@test:~/cix_noe_sdk_25_q3_release$ pip3 install -r requirements.txt
```


If the download speed of Python packages is slow, you can use the following
method to replace the Python source:

1. Create a pip configuration directory

```console
test@test:~/cix_noe_sdk_25_q3_release$ mkdir -p ~/.pip
2. Edit configuration file
test@test:~/cix_noe_sdk_25_q3_release$ cat > ~/.pip/pip.conf << EOF
[global]
index-url = https://pypi.tuna.tsinghua.edu.cn/simple
trusted-host = pypi.tuna.tsinghua.edu.cn
timeout = 6000
EOF
```


3. Then run the installation command again.

9) Execute the following command to install the NOE compiler.

```console
test@test:~/cix_noe_sdk_25_q3_release$ ./env_setup.sh
```


10) After installation, use the following command. If you can see the version number, it
indicates that the NOE compiler has been successfully installed.

```console
test@test:~/cix_noe_sdk_25_q3_release$ cixbuild -v
/home/test/.local/bin/cixbuild version: 6.1.3407
```


### 3.45.3. Example of using NOE SDK

This section describes how to compile and run a neural network model using the CIX
NOE SDK. Using ResNet50 as an example, demonstrate how to process pre trained
models step by step and run them on the NPU of the development board. The complete
case (including code and script) can be obtained from CIX AI Model Hub.

1) Please install the NOE compiler in the NOE SDK first. For specific instructions,
please refer to the installation method section of the NOE SDK .

2) Then download the CIX AI Model Hub on the X86_64 Linux system. Please refer to
the instructions in the section on downloading the CIX AI Model Hub for the download
method. The downloaded code repository is shown below:

```console
test@test:~$ ls ai_model_hub_25_Q3
configuration.json demos LICENSE README.md requirements.txt
utils datasets EULA.md models ReleaseNote.md scripts
```

3) The following demonstrates the method of compiling and deploying the model using
the onnx_resnet_v1_50 case as an example. Firstly, enter the directory where the
onnx_resnet_v1_50 case is located in the CIX AI Model Hub.

```console
test@test:~$ cd \
ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_resnet_v1_50
```


4) The files included in the onnx_resnet_v1_50 case are shown below. By default, the
converted model files resnet50-v1-12-sim.onnx and resnet_v1_50.cix can be directly used.
We can delete them first and then manually generate them. If we do not delete them, we
can directly generate an overwrite afterwards.
test@test:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_re
snet_v1_50$ tree
.
├── cfg
│ └── onnx_resnet_v1_50build.cfg
├── datasets
│ └── calib_data.npy
├── inference_npu.py
├── inference_onnx.py
├── label.txt
├── main.cpp
├── makefile
├── model
│ ├── LICENSE.txt
│ ├── resnet50-v1-12.onnx
│ └── resnet50-v1-12-sim.onnx
├── noe_utils
│ └── cix_noe_standard_api.h
├── ReadMe.md
├── resnet_v1_50.cix
├── test_data
│ ├── ILSVRC2012_val_00002899.JPEG
│ ├── ILSVRC2012_val_00021564.JPEG
│ ├── ILSVRC2012_val_00024154.JPEG
│ ├── ILSVRC2012_val_00037133.JPEG
│ └── ILSVRC2012_val_00045790.JPEG
└── Tutorials.ipynb

5 directories, 19 files

5) Using the ONNX Simplifier tool to simplify and optimize the ONNX model is
optional. If you skip this step, please note that the input_model parameter in the cfg
configuration file needs to be modified accordingly.
test@test:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_re
snet_v1_50$ onnxsim model/resnet50-v1-12.onnx model/resnet50-v1-12-sim.onnx


![p424](img/p424-2.jpg)


a. Command parsing:
a) onnxsim : Command line tool for ONNX Simplifier
b) model/resnet50-v1-12.onnx : Original ONNX model file input
c) model/resnet50-v1-12-sim.onnx : Simplified ONNX model file output
b. onnxsim mainly performs the following optimizations:
a) Operator fusion: Merge BatchNormalization with adjacent Conv layers
b) Constant folding: precomputing static constant expressions
c) Redundant node elimination: Remove nodes that do not affect output
d) Graph structure optimization: simplifying the calculation of graph topology

6) A calibration data has been prepared for the onnx_resnet_v1_50 case, and new
calibration data can be generated if necessary. Please note that the calibration_data
parameter in the cfg configuration file after using the self generated calibration dataset
needs to be modified accordingly.
a. The default calibration data is as follows:
test@test:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_re
snet_v1_50 $ ls datasets
calib_data.npy
b. The method of generating calibration data by oneself is as follows:
a) Prepare the calibration dataset. The test_data directory already contains
multiple image files of the calibration dataset, and more can be added.
test@test:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_re
snet_v1_50$ tree test_data
test_data/
├── ILSVRC2012_val_00002899.JPEG
├── ILSVRC2012_val_00021564.JPEG
├── ILSVRC2012_val_00024154.JPEG
├── ILSVRC2012_val_00037133.JPEG
└── ILSVRC2012_val_00045790.JPEG

0 directories, 5 files
b) Install dependency packages:
test@test:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_re
snet_v1_50$ pip3 install imageio
c) Then use the following python script to generate a new calibration file:
test@test:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_re
snet_v1_50$ vim gen_calib_data.py
import sys
import os
import numpy as np
_abs_path = os.path.join(os.getcwd(), "../../../../")
sys.path.append(_abs_path)
from utils.image_process import imagenet_preprocess_method1

from utils.tools import get_file_list

```console
# Get a list of images from the provided path
images_path = "test_data"
images_list = get_file_list(images_path)
data = []
for image_path in images_list:
input = imagenet_preprocess_method1(image_path)
data.append(input)
# concat the data and save calib dataset
data = np.concatenate(data, axis=0)
print(data.shape)
np.save("datasets/calib_data_new.npy", data)
print("Generate calib dataset success.")
```


test@test:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_re
snet_v1_50$ python3 gen_calib_data.py
(5, 3, 224, 224)
Generate calib dataset success.
d) The newly generated calibration dataset is datasets/calib_data_new.npy .
test@test:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_re
snet_v1_50$ ls datasets
calib_data_new.npy calib_data.npy

7) The default content of the cfg configuration file used for quantization and compilation
is as follows:
test@test:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_re
snet_v1_50$ cat cfg/onnx_resnet_v1_50build.cfg
[Common]
mode = build

[Parser]
model_type = onnx
model_name = resnet_v1_50
detection_postprocess =
model_domain = image_classification
input_model = model/resnet50-v1-12-sim.onnx
output_dir = ./out
input_shape = [1, 3, 224, 224]
input = data
[Optimizer]
output_dir = ./out
calibration_data = datasets/calib_data.npy
calibration_batch_size = 16
dataset = numpydataset
save_statistic_info = True
cast_dtypes_for_lib = True
global_calibration = adaround[10, 10, 32, 0.01]

[GBuilder]
target = X2_1204MP3
outputs = resnet_v1_50.cix

8) The command to compile the model using the cixbuild tool through calibration data is
as follows:
a. Set environment variables:
a) The command without using the anaconda3 virtual Python environment is as
follows:

```console
test@test:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_resnet_v1_50$ export \
LD_LIBRARY_PATH=~/.local/lib/python3.10/site-packages/AIPUBuilder/simulator-lib:$LD_LIBRARY_PATH
```

b) The command for using the anaconda3 virtual Python environment is as
follows:

```console
test@test:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_resnet_v1_50$ export \
LD_LIBRARY_PATH=~/anaconda3/envs/py310/lib/python3.10/site-packages/AIPUBuilder/simulator-lib:$LD_LIBRARY_PATH
```



![p427](img/p427-2.jpg)


If the error still occurs during testing, you can search globally in the system for the
path where the libaipu_simulator_x2.so library is located, and then refer to the command
above to set the environment variables.
b. The command to compile the model is as follows:
test@test:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_re
snet_v1_50$ cixbuild cfg/onnx_resnet_v1_50build.cfg
[I] Build with version 6.1.3407
[I] Parsing model....
[I] [Parser]: Begin to parse onnx model resnet_v1_50...
......
[I] [Parser]: The input tensor(s) is/are: data_0
[I] [Parser]: Input data from cfg is shown as tensor data_0 in IR!
[I] [Parser]: 0 error(s), 0 warning(s) generated.
[I] [Parser]: Parser done!
[I] [Parser]: Parser cost 5.21 seconds.
[I] Parse model complete
[I] Simplifying float model.
[I] [IRChecker] Start to check IR:
/home/test/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_res
net_v1_50/out/internal_2025_10_24_22_9_34_rth1u/resnet_v1_50.txt
[I] [IRChecker] model_name: resnet_v1_50
[I] [IRChecker] IRChecker: All IR pass (Checker Plugin disabled)
[I] [graph.cpp :1605] loading graph weight:
/home/test/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_res
net_v1_50/./out/internal_2025_10_24_22_9_34_rth1u/resnet_v1_50.bin size: 0x61641a0
[I] Start to simplify the graph...
[I] Using fixed-point full optimization, it may take long long time ....
[I] Simplify Done.
[I] Simplify float model Done.
[I] Optimizing model....
[I] [OPT] [22:09:39]: [arg_parser] is running.
[I] [OPT] [22:09:39]: tool name: Compass-Optimizer, version: 1.3.3407, use cuda: False,
running device: cpu
[I] [OPT] [22:09:39]: [quantization config Info][model name]: resnet_v1_50,
[quantization method for weight]: per_tensor_symmetric_restricted_range, [quantization
method for activation]: per_tensor_symmetric_full_range, [calibation strategy for weight]:
extrema, [calibation strategy for activation]: mean, [quantization precision]:
activation_bits=8, weight_bits=8, bias_bits=32, lut_items_in_bits=8

[I] [OPT] [22:09:39]: Suggest using "aipuchecker" to validate the IR firstly if you are not
sure about its validity.
[I] [OPT] [22:09:39]: IR loaded.
Building graph: 100%| █████████ | 75/75 [00:00<00:00, 679.34it/s]
[I] [OPT] [22:09:39]: Begin to load weights.
[I] [OPT] [22:09:39]: Weights loaded.
......
[I] [aipu_plugin.cpp: 344] Concat(resnetv17_stage1__plus1/tile/concat) uses
performance-lib
[I] [aipu_plugin.cpp: 344] Concat(resnetv17_stage2__plus3/tile/concat) uses
performance-lib
[I] [actg.cpp : 471] new sgnode with actg: 0
[I] [datalayout_schedule.cpp:2507] Layout loss: 136
[I] [datalayout_schedule.cpp:2508] Layout scheduling ...
[I] [datalayout_schedule.cpp:2511] The layout loss for graph resnet_v1_50: 0
[I] [datalayout_schedule.cpp:1415] The graph resnet_v1_50 post optimized score:0
[I] [datalayout_schedule.cpp:1419] layout schedule costs: 2.27663ms
[I] [IRChecker] Start to check IR:
[I] [IRChecker] model_name: cost_model
[I] [IRChecker] IRChecker: All IR pass
[I] [load_balancer.cpp:3051] enable multicore schedule optimization for load balance
strategy 0 it may degrade performance on single core targets.
[I] [soms_scheduler.cpp: 195] [EVAL] init time t1: 674 ms
[I] [soms_scheduler.cpp: 201] [EVAL] unsafe check time t2: 241 ms
[I] [soms_scheduler.cpp: 922] not found!
[I] [soms_scheduler.cpp: 947] get max in loop 0
[I] [soms_scheduler.cpp: 214] [EVAL] mem assignment time t3: 107 ms
[I] [builder.cpp:1808] [EVAL] duration time of mem allocation: 1038 ms
[I] [builder.cpp:1927] The graph DDR Footprint requirement(estimation) of feature maps:
[I] [builder.cpp:1928] Read and Write:30.41MB
[I] [builder.cpp:1109] Reduce constants memory size: 1.957MB
[I] [builder2.cpp:1694] memory statistics for this graph (resnet_v1_50)
[I] [builder.cpp: 614] Text section: 0x0000c2b0 Bytes ( 0.048MB)
[I] [builder.cpp: 614] Weight section: 0x010e26e0 Bytes ( 16.884MB)
[I] [builder.cpp: 614] Ro section: 0x00000b00 Bytes ( 0.003MB)
[I] [builder.cpp: 614] Desc section: 0x00026500 Bytes ( 0.150MB)
[I] [builder.cpp: 614] Stack section: 0x000c0c00 Bytes ( 0.753MB)
[I] [builder.cpp: 614] Workspace section: 0x00000000 Bytes ( 0.000MB)
[I] [builder.cpp: 614] Activations section: 0x00304804 Bytes ( 3.018MB)
[I] [builder.cpp: 614] Total: 0x014dad94 Bytes ( 20.855MB)
[I] [tools.cpp :1480] - compile time: 1.905 s
[I] [tools.cpp :1382] With GM optimization, DDR Footprint stastic(estimation):
[I] [tools.cpp :1389] Read and Write:39.89MB
[I] [tools.cpp :1436] - draw graph time: 0.001 s
[I] [tools.cpp :1991] remove global cwd:
/tmp/2598acfa425076f3c1a612b420875c94fdb999b17d3b72f2641e827afe3c8
build success.......
Total errors: 0, warnings: 7

9) The model file generated by cixbuild compilation is as follows:
test@test:~/ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_re
snet_v1_50$ ls *.cix
resnet_v1_50.cix

4) Then upload the compiled resnet_v1_50.cix model file to the Linux system of the
development board. The steps for testing the model on the Linux system of the
development board are as follows:
a. Download CIX AI Model Hub on the Linux system of the development board
according to the instructions in the section on downloading CIX AI Model
Hub .
b. Install dependency packages on the Linux system of the development board
according to the instructions in the section on installing NPU dependency
packages .
c. Then replace the CIX AI Model Hub with the recently uploaded
resnet_v1_50.cix model file
ai_model_hub_25_Q3/models/ComputeVision/Image_Classification/onnx_re
snet_v1_50/resnet_v1_50.cix Model.
d. Then, follow the instructions in the section on onnx_resnet_v1_50 case to test
the newly compiled model file.
