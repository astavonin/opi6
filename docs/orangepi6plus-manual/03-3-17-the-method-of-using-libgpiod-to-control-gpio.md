# 3.17. The method of using libgpiod to control GPIO


3.17.1. Overview
libgpiod is a toolkit specifically designed for operating GPIO (pins that can be used
as inputs or outputs) on Linux systems. It not only has low-level libraries for C language,
but also interfaces for high-level languages such as Python, and comes with several
command-line tools, which are quite convenient.

### 3.17.2. Ensure that the 40pin pin is set to GPIO function

Before using GPIO, please ensure that the pins in the 40Pin of the development
board have been set to GPIO function.

1) The Linux6.1 kernel system needs to ensure that the 0th device tree is used at startup.


![p148](img/p148-3.jpg)

2) For Linux 6.6 kernel systems in the case of ACPI, please ensure that the BIOS version
viewed using the dmidecode command is v1.0_for_opi6plus_linux . If not, please refer
to the section on how to burn BIOS firmware to SPI Flash on the development board
to update the BIOS firmware.

```console
orangepi@orangepi:~$ sudo dmidecode -s bios-version
v1.0_for_opi6plus_linux
```


### 3.17.3. Installing libgpiod

The command to install libgpiod in the Debian/Ubuntu system is as follows:

```console
orangepi@orangepi:~$ sudo apt update
orangepi@orangepi:~$ sudo apt install -y libgpiod-dev libgpiod2 gpiod libgpiod-doc
orangepi@orangepi:~$ sudo apt install -y python3-libgpiod
```


### 3.17.4. Basic Concepts

GPIO chip : Each GPIO controller is treated as a GPIO chip, typically represented as
/dev/gpiochipX (where X is a number) in the system.

GPIO Line ： Each GPIO chip provides multiple GPIO lines (pins), each with a unique
offset (starting from 0).

### 3.17.5. GPIO chips and GPIO lines corresponding to GPIO pins

1) Linux6.1 内核：
Pin Pin
GPIO Line GPIO chip GPIO GPIO GPIO chip GPIO Line
number number
3.3V 1 2 5V
13 gpiochip3 GPIO056 3 4 5V
12 gpiochip3 GPIO055 5 6 GND
22 gpiochip4 GPIO097 7 8 GPIO105 gpiochip4 30
GND 9 10 GPIO106 gpiochip4 31
0 gpiochip1 GPIO015 11 12 GPIO017 gpiochip1 2
1 gpiochip1 GPIO016 13 14 GND
24 gpiochip4 GPIO099 15 16 GPIO100 gpiochip4 25
3.3V 17 18 GPIO018 gpiochip1 3
17 gpiochip0 GPIO028 19 20 GND
14 gpiochip0 GPIO025 21 22 GPIO019 gpiochip1 4
18 gpiochip0 GPIO029 23 24 GPIO026 gpiochip0 15
GND 25 26 GPIO027 gpiochip0 16
5 gpiochip3 GPIO048 27 28 GPIO047 gpiochip3 4
5 gpiochip1 GPIO020 29 30 GND
8 gpiochip1 GPIO023 31 32 GPIO021 gpiochip1 6
9 gpiochip1 GPIO024 33 34 GND
14 gpiochip3 GPIO057 35 36 GPIO022 gpiochip1 7
17 gpiochip3 GPIO060 37 38 GPIO061 gpiochip3 18
GND 39 40 GPIO062 gpiochip3 19

2) Linux6.6 内核 +ACPI ：
Pin Pin
GPIO Line GPIO chip GPIO GPIO GPIO chip GPIO Line
number number
3.3V 1 2 5V
13 gpiochip0 GPIO056 3 4 5V
12 gpiochip0 GPIO055 5 6 GND
22 gpiochip1 GPIO097 7 8 GPIO105 gpiochip1 30
GND 9 10 GPIO106 gpiochip1 31
0 gpiochip6 GPIO015 11 12 GPIO017 gpiochip6 2
1 gpiochip6 GPIO016 13 14 GND
24 gpiochip1 GPIO099 15 16 GPIO100 gpiochip1 25
3.3V 17 18 GPIO018 gpiochip6 3
17 gpiochip4 GPIO028 19 20 GND
14 gpiochip4 GPIO025 21 22 GPIO019 gpiochip6 4
18 gpiochip4 GPIO029 23 24 GPIO026 gpiochip4 15
GND 25 26 GPIO027 gpiochip4 16
5 gpiochip0 GPIO048 27 28 GPIO047 gpiochip0 4
5 gpiochip6 GPIO020 29 30 GND
8 gpiochip6 GPIO023 31 32 GPIO021 gpiochip6 6
9 gpiochip6 GPIO024 33 34 GND
14 gpiochip0 GPIO057 35 36 GPIO022 gpiochip6 7
17 gpiochip0 GPIO060 37 38 GPIO061 gpiochip0 18
GND 39 40 GPIO062 gpiochip0 19

### 3.17.6. Instructions for using command-line tools

1) The gpiodetect command can list all GPIO chips:
a. Linux6.1 ：

```console
orangepi@orangepi6plus:~$ sudo gpiodetect
gpiochip0 [16004000.gpio-controller] (32 lines)
gpiochip1 [16005000.gpio-controller] (10 lines)
gpiochip2 [16006000.gpio-controller] (10 lines)
gpiochip3 [4120000.gpio-controller] (32 lines)
gpiochip4 [4130000.gpio-controller] (32 lines)
gpiochip5 [4140000.gpio-controller] (32 lines)
gpiochip6 [4150000.gpio-controller] (17 lines)
gpiochip7 [unknown] (104 lines)
```

b. Linux6.6 ：

```console
orangepi@orangepi:~$ sudo gpiodetect
gpiochip0 [CIXH1002:00] (32 lines)
gpiochip1 [CIXH1003:00] (32 lines)
gpiochip2 [CIXH1003:01] (32 lines)
gpiochip3 [CIXH1003:02] (17 lines)
gpiochip4 [CIXH1003:03] (32 lines)
gpiochip5 [CIXH1003:04] (10 lines)
gpiochip6 [CIXH1003:05] (10 lines)
```


2) The gpioinfo command can view detailed information of all GPIO chips:

```console
orangepi@orangepi:~$ sudo gpioinfo
gpiochip0 - 32 lines:
line 0: unnamed unused input active-high
line 1: unnamed unused input active-high
line 2: unnamed unused input active-high
......
```


3) The gpioset command can set GPIO pins to output mode and simultaneously set high
or low levels.
a. Linux6.1 ：
a) For example, according t o the table in the GPIO chip and GPIO Line
section corresponding to GPIO pins, in the Linux 6.1 kernel system, the
GPIO chip corresponding to pin 3 of the 40pin development board is
gpiochip3 , and GPIO Line is 13 . The following command can be used to set
the GPIO pin to output+high level . After setting up, use a multimeter to
measure pin 3, and you can see that the voltage is 3.3V.

```console
orangepi@orangepi:~$ sudo gpioset gpiochip3 13=1
```

b) 比 For example, according to the table in the GPIO chip and GPIO Line
section corresponding to GPIO pins, in the Linux 6.1 kernel system, the
GPIO chip corresponding to pin 3 of the 40pin development board is
gpiochip3 , and GPIO Line is 13 . The following command can be used to set
the GPIO pin to output+low level . After setting up, use a multimeter to
measure pin 3, and you can see that the voltage is 0v.

```console
orangepi@orangepi:~$ sudo gpioset gpiochip3 13=0
```

b. Linux6.6 ：
a) For example, according to the table in the GPIO chip and GPIO Line section
corresponding to GPIO pins, in the Linux 6.6 kernel system, the GPIO chip
corresponding to pin 3 of the 40pin development board is gpiochip0 , and
GPIO Line is 13 . The following command can be used to set the GPIO pin
to output+high level . After setting up, use a multimeter to measure pin 3,
and you can see that the voltage is 3.3v.

```console
orangepi@orangepi:~$ sudo gpioset gpiochip0 13=1
```

b) For example, according to the table in the GPIO chip and GPIO Line section
corresponding to GPIO pins, in the Linux 6.6 kernel system, the GPIO chip
corresponding to pin 3 of the 40pin development board is gpiochip0 , and
G PIO Line is 13. The following command can be used to set the GPIO
pin to output+low level . After setting up, use a multimeter to measure pin 3,
and you can see that the voltage is 0v.

```console
orangepi@orangepi:~$ sudo gpioset gpiochip0 13=0
```


4) gpioget command can set GPIO pins to input mode and read the level status of the
pins.
a. Linux6.1 ：
a) For example, according to the table in the GPIO chip and GPIO Line section,
it can be seen that for Linux 6.1 kernel systems, the GPIO chip
corresponding to pin 3 of the 40pin development board is gpiochip3 , and
the GPIO Line is 13 .
b) Connect the 3rd pin of the 40pin development board to GND using a
DuPont wire, such as to the 9th GND pin. Then, use the following command
to set the GPIO pin to input mode and read the GPIO value as 0 .

```console
orangepi@orangepi:~$ sudo gpioget gpiochip3 13
0
```

c) Connect the 3rd pin of the 40pin development board to 3.3V using a DuPont
wire, such as to the 17th 3.3V pin. Then, use the following command to set
the GPIO pin to input mode and read the GPIO value as 1 .

```console
orangepi@orangepi:~$ sudo gpioget gpiochip3 13
1
```

b. Linux6.6 ：
a) For example, according to the table in the GPIO chip and GPIO Line section
corresponding to GPIO pins, in the Linux 6.6 kernel system, the GPIO chip
corresponding to pin 3 of the 40 pin development board is gpiochip0 , and
the GPIO Line is 13 .
b) Connect the 3rd pin of the 40pin development board to GND using a
DuPont wire, such as to the 9th GND pin. Then, use the following command
to set the GPIO pin to input mode and read the GPIO value as 0 .

```console
orangepi@orangepi:~$ sudo gpioget gpiochip0 13
0
```

c) Connect the 3rd pin of the 40pin development board to 3.3V using a DuPont
wire, such as to the 17th 3.3V pin. Then, use the following command to set
the GPIO pin to input mode and read the GPIO value as 1 .

```console
orangepi@orangepi:~$ sudo gpioget gpiochip0 13
1
```


5) gpiomon command is used to monitor level change events (interrupts) of GPIO pins,
such as button presses/releases, sensor triggers, etc. It is based on the GPIO character
device event mechanism of the Linux kernel, which is more efficient and reliable than
polling, and supports information such as timestamps and edge types.
a. Linux6.1 ：
a) For example, according to the table in the GPIO chip and GPIO Line section,
it can be seen that for Linux 6.1 kernel systems, the GPIO chip
corresponding to pin 3 of the 40pin development board is gpiochip3 , and
the GPIO Line is 13 .
b) Running the following command can monitor all level changes of pin 3,
including rising and falling edges.

```console
orangepi@orangepi:~$ sudo gpiomon gpiochip3 13
```

b. Linux6.6 ：
a) For example, according to the table in the GPIO chip and GPIO Line section
corresponding to GPIO pins, in the Linux 6.6 kernel system, the GPIO chip
corresponding to pin 3 of the 40 pin development board is gpiochip0 , and
the GPIO Line is 13 .
b) 运行下面的命令可以监控 3 号引脚的所有电平变化，包括上升沿和下降
沿。

```console
orangepi@orangepi:~$ sudo gpiomon gpiochip0 13
```

c. If you use a DuPont wire to connect pin 3 to GND, such as pin 9, you can see the
following output:
event: FALLING EDGE offset: 13 timestamp: [ 9374.055072942]
d. Then disconnect the DuPont line, and you can see the following output:
event: RISING EDGE offset: 13 timestamp: [ 9696.031837400]
e. Note that during testing, it is normal for multiple interrupt events to be triggered
during a single plug and unplug.

### 3.17.7. C Language API Code Example

1) Write the following code in the Linux system of the development board.
注意，如果是 Linux6.1 内核的系统，代码中的 gpiochip0 需要修改为 gpiochip3 。

```console
orangepi@orangepi:~$ vim gpio_set.c
```


#include <gpiod.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

#define CHIPNAME " gpiochip0 "
#define GPIO_OFFSET 13 // 对应 40pin 中的 3 号引脚

int main(int argc, char *argv[])
{
struct gpiod_chip *chip;
struct gpiod_line *line;
int value, ret;

// 检查命令行参数
if (argc != 2) {
fprintf(stderr, " 用法 : %s <0|1>\n", argv[0]);
return 1;
}

value = atoi(argv[1]);
if (value != 0 && value != 1) {
fprintf(stderr, " 错误 : 电平值必须是 0 或 1\n");
return 1;
}

// 打开 GPIO 芯片
chip = gpiod_chip_open_by_name(CHIPNAME);
if (!chip) {
perror(" 无法打开 GPIO 芯片 ");
return 1;
}

// 获取指定引脚
line = gpiod_chip_get_line(chip, GPIO_OFFSET);
if (!line) {
perror(" 无法获取 GPIO 引脚 ");
gpiod_chip_close(chip);
return 1;
}

// 请求为输出模式（消费者名为 "gpio_set" ）
ret = gpiod_line_request_output(line, "gpio_set", 0); // 初始设为低
if (ret < 0) {
perror(" 无法请求输出模式（可能被占用或无权限） ");
gpiod_chip_close(chip);
return 1;
}

// 设置电平
ret = gpiod_line_set_value(line, value);
if (ret < 0) {
perror(" 设置 GPIO 值失败 ");
} else {
printf("GPIO %s 的引脚 %d 已设为 %s\n",
CHIPNAME, GPIO_OFFSET, value ? " 高电平 " : " 低电平 ");
}

// 释放资源（可选，程序退出时会自动释放）
gpiod_line_release(line);
gpiod_chip_close(chip);

return 0;
}

2) The command to compile the code is as follows:

```console
orangepi@orangepi:~$ gcc -o gpio_set gpio_set.c -lgpiod
```


3) The compiled program is shown below:

```console
orangepi@orangepi:~$ ls gpio_set
gpio_set
```


4) The following command can set pin 3 of the 40 pins to high level.

```console
orangepi@orangepi:~$ sudo ./gpio_set 1
GPIO gpiochip0 的引脚 13 已设为 高电平
```


5) The following command can set pin 3 of the 40 pins to a low level.

```console
orangepi@orangepi:~$ sudo ./gpio_set 0
GPIO gpiochip0 的引脚 13 已设为 低电平
```


### 3.17.8. Python API Code Example

1) Write the following code in the Linux system of the development board.
Note that if it is a Linux 6.1 kernel system, the gpiochip0 in the code needs to be
modified to gpiochip3.

```console
orangepi@orangepi:~$ vim gpio_set.py
```


#!/usr/bin/env python3
import sys
import gpiod
CHIPNAME = " gpiochip0 "
GPIO_OFFSET = 13 # 对应 40pin 中的 3 号引脚

def main():
if len(sys.argv) != 2:
print(f" 用法 : {sys.argv[0]} <0|1>", file=sys.stderr)
sys.exit(1)

try:
value = int(sys.argv[1])
assert value in (0, 1)
except (ValueError, AssertionError):
print(" 错误 : 电平值必须是 0 或 1", file=sys.stderr)
sys.exit(1)

```console
# 打开芯片
with gpiod.Chip(CHIPNAME) as chip:
# 获取引脚
line = chip.get_line(GPIO_OFFSET)
# 请求为输出模式
line.request(consumer="gpio_set_py", type=gpiod.LINE_REQ_DIR_OUT)
# 设置电平
line.set_value(value)
print(f"GPIO {CHIPNAME} 的引脚 {GPIO_OFFSET} 已设为 {' 高电平 ' if value else ' 低电平 '}")
```


if __name__ == "__main__":
main()

2) The following command can set pin 3 of the 40 pins to high level.

```console
orangepi@orangepi:~$ sudo python3 gpio_set.py 1
GPIO gpiochip0 的引脚 13 已设为 高电平
```


3) The following command can set pin 3 of the 40 pins to a low level.

```console
orangepi@orangepi:~$ sudo python3 gpio_set.py 0
GPIO gpiochip0 的引脚 13 已设为 低电平
```


### 3.17.9. More Usage Information

For more instructions on using libgpiod, please refer to the content on the following
webpage.
https://libgpiod.readthedocs.io/en/latest/index.html
