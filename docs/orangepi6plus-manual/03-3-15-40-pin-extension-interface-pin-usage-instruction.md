# 3.15. 40 Pin Extension Interface Pin Usage Instructions



![p134](img/p134-2.jpg)


1) Please refer to the figure below for the order of the 40-pin expansion interface pins on
the development board. ：


![p134](img/p134-3.jpg)


2) The functions of the 40-pin interface pins of the development board are as follows: ：
a. Below is the complete pin diagram of the 40-pin interface ：


![p135](img/p135-2.jpg)


b. The following color picture contains part of the content in the above table ：


![p135](img/p135-3.jpg)


c. The table below is the content of the left half of the complete table above, which
is clearer.


![p136](img/p136-2.jpg)


d. The table below is the content of the right half of the complete table above,
which is clearer.


![p136](img/p136-3.jpg)


The table above shows the base addresses of the corresponding controller
registers for PWM, I2C, and UART. This is useful for checking which pin on the
40-pin header a node corresponds to in /sys/class.

3) There are a total of 28 GPIO ports in the 40-pin interface, and the voltage of all GPIO
ports is 3.3v.
