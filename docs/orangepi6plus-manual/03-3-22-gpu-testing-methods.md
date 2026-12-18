# 3.22. GPU testing methods


1) Before testing the performance of the GPU, you can set both the CPU and GPU to
performance mode. The command is as follows ：
a. The command to set the CPU to performance mode is as follows ：

```console
orangepi@orangepi:~$ echo performance | sudo tee \
/sys/devices/system/cpu/cpu*/cpufreq/scaling_governor
```

b. The command to set the GPU to performance mode is as follows ：
a) Linux6.1 ：

```console
orangepi@orangepi:~$ echo performance | sudo tee \
/sys/class/misc/mali0/device/devfreq/15000000.gpu/governor
```

b) Linux6.6 ACPI ：

```console
orangepi@orangepi:~$ echo performance | sudo tee \
/sys/class/misc/mali0/device/devfreq/CIXH5000\:00/governor
```

c. After the settings are completed, if the following commands all output
"performance", it means that the performance mode of the CPU and GPU has
been set successfully.
a) Linux6.1 ：

```console
orangepi@orangepi:~$ sudo cat /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor
orangepi@orangepi:~$ sudo cat /sys/class/misc/mali0/device/devfreq/15000000.gpu/governor
```



![p171](img/p171-2.jpg)


b) Linux6.6 ACPI ：

```console
orangepi@orangepi:~$ sudo cat /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor
orangepi@orangepi:~$ sudo cat /sys/class/misc/mali0/device/devfreq/CIXH5000\:00/governor
```



![p172](img/p172-2.jpg)


2) The following table shows how to view GPU usage, GPU clock frequency, and the
number of GPU cores used ：

```console
orangepi@orangepi:~$ sudo gpu_utilization_clock_tracing
GPU utilisation: 55.67% , clock: 1000.00MHz , core_number: 10 , core_mask: 0x550555
```


3) glmark2-es2-wayland is used to test the performance of GPU OpenGL ES in the
Wayland environment. The specific test method is as follows ：
a. Open a terminal on your desktop and run the following command.

```console
orangepi@orangepi:~$ glmark2-es2-wayland
```

b. If GL_RENDERER is Mali-G720-Immortalis , it means that the hardware GPU
is used.


![p172](img/p172-3.jpg)


c. The test output results are shown below, with the benchmark score at the bottom.


![p173](img/p173-2.jpg)


4) glmark2-es2 is used to test the performance of GPU OpenGL ES in X11 environment.
The specific test method is as follows ：
a. Open a terminal on your desktop and run the following command.

```console
orangepi@orangepi:~$ glmark2-es2
```

b. If GL_RENDERER is Mali-G720-Immortalis, it means that the hardware GPU
is used.


![p174](img/p174-2.jpg)


c. The test output results are shown below, with the running score at the bottom.


![p174](img/p174-3.jpg)


5) glmark2-wayland is used to test the performance of GPU OpenGL in the Wayland
environment. The specific test method is as follows ：
a. Open a terminal on your desktop and run the following command.

```console
orangepi@orangepi:~$ glmark2-wayland
```

b. If GL_RENDERER is Mali-G720-Immortalis , it means that the hardware GPU
is used.


![p175](img/p175-2.jpg)


c. The test output results are shown below, with the benchmark score at the bottom.


![p175](img/p175-3.jpg)

6) glmark2 is used to test the OpenGL performance of the GPU in the X11 environment.
The specific test method is as follows ：
a. Open a terminal on your desktop and run the following command.

```console
orangepi@orangepi:~$ glmark2
```

b. If GL_RENDERER is Mali-G720-Immortalis , it means that the hardware GPU
is used.


![p176](img/p176-2.jpg)


c. The test output results are shown below, with the running score at the bottom.


![p177](img/p177-2.jpg)


7) vkcube can be used to verify whether the Vulkan API installation, driver and basic
functions are normal in the X11 environment. The specific test method is as follows ：
a. Open a terminal on your desktop and run the following command.

```console
orangepi@orangepi:~$ vkcube
```

b. If you see the output of Mali-G720-Immortalis and a textured cube rotating
smoothly and fluidly in the window without any error messages or crashes, the
test was successful.


![p178](img/p178-2.jpg)


8) vkcube-wayland can be used to verify whether the installation, driver and basic
functions of the Vulkan API in the Wayland environment are normal. The specific test
method is as follows ：
a. Open a terminal on your desktop and run the following command.

```console
orangepi@orangepi:~$ vkcube-wayland
```

b. If you see the output of Mali-G720-Immortalis and a textured cube rotating
smoothly and fluidly in the window without any error messages or crashes, the
test was successful.


![p178](img/p178-3.jpg)


9) clpeak is a professional benchmark tool designed to measure the "peak" theoretical
computing performance and memory bandwidth of OpenCL devices. It tests the general
computing capabilities of the GPU, not its graphics rendering capabilities. The test
method is as follows:
a. Run the following command ：

```console
orangepi@orangepi:~$ clpeak
```

b. The test results are as follows. Ensure that the device is Mali-G720-Immortalis ,
indicating that the hardware GPU is being used.

```console
orangepi@orangepi:~$ clpeak
```


Platform: ARM Platform
Device: Mali-G720-Immortalis r0p0
Driver version : 3.0 (Linux ARM64)
Compute units : 10
Clock frequency : 1000 MHz

Global memory bandwidth (GBPS)
float : 37.66
float2 : 38.64
float4 : 36.93
float8 : 30.33
float16 : 9.83

Single-precision compute (GFLOPS)
float : 1993.14
float2 : 2214.55
float4 : 2270.73
float8 : 2293.11
float16 : 2290.41

Half-precision compute (GFLOPS)
half : 2025.29
half2 : 3957.35
half4 : 4336.04
half8 : 4462.95
half16 : 4467.78

No double precision support! Skipped

Integer compute (GIOPS)
int : 317.78
int2 : 317.59
int4 : 317.78
int8 : 317.99
int16 : 317.19

Integer compute Fast 24bit (GIOPS)
int : 317.15
int2 : 317.48
int4 : 316.41
int8 : 317.42
int16 : 316.88

Transfer bandwidth (GBPS)
enqueueWriteBuffer : 8.59
enqueueReadBuffer : 14.26
enqueueWriteBuffer non-blocking : 8.66
enqueueReadBuffer non-blocking : 14.26
enqueueMapBuffer(for read) : 412977.62
memcpy from mapped ptr : 14.25
enqueueUnmap(after write) : 660764.25
memcpy to mapped ptr : 8.65

Kernel launch latency : 22.12 us
