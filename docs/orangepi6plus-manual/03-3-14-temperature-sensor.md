# 3.14. Temperature sensor


1) There are 13 temperature sensors in the SoC. The command to view the system
temperature sensors is:
a. Linux6.1 ：

```console
orangepi@orangepi:~$ sensors
scmi_sensors-virtual-0
Adapter: Virtual device
VPU: +41.0°C
GPU_btm: +41.0°C
GPU_top: +42.0°C
SOC_BRC: +44.0°C
DDR_btm: +45.0°C
DDR_top: +45.0°C
CI: +43.0°C
NPU: +43.0°C
CPU_M1: +42.0°C
CPU_B1: +43.0°C
CPU_M0: +44.0°C
CPU_B0: +44.0°C
SOC_TRC: +44.0°C
GPU_AVE: +42.0°C
PCB_HOT: +41.0°C
PCB_AMB: +36.0°C
PCB_USER: +0.0°C
```


battery-isa-0000
Adapter: ISA adapter
in0: 0.00 V
curr1: 0.00 A
b. Linux6.6 ACPI ：

```console
orangepi@orangepi:~$ sensors
acpitz-acpi-0
Adapter: ACPI interface
temp1: +41.0°C
temp2: +41.0°C
temp3: +43.0°C
temp4: +44.0°C
temp5: +48.0°C
temp6: +43.0°C
temp7: +43.0°C
temp8: +47.0°C
temp9: +44.0°C
temp10: +45.0°C
temp11: +43.0°C
temp12: +44.0°C
temp13: +42.0°C
```


2) The command to check the current temperature of the NVMe SSD is as follows. Note
that nvme0 in the command needs to be replaced with the actual node name of the
SSD.

```console
orangepi@orangepi:~$ sudo smartctl -a /dev/nvme0 | grep "Temperature:"
Temperature: 40 Celsius
```

