# 3.5. Test instructions for onboard LED lights


1) There are three LED lights on the development board, red, blue, and green, located as
shown in the following figure:


![p65](img/p065-2.jpg)


2) As long as the development board is connected to the Type-C power supply, the
blue LED light will remain on, which is controlled by hardware and cannot be
turned off by software. The blue LED light can determine whether the power supply
of the development board has been turned on normally.

3) The green LED light will flash continuously after the development board is turned on,
which is controlled by software. If the green LED light does not flash after pressing the
power button to turn on the development board, it indicates that there is a problem with
the board startup (provided that the green LED light is not broken).

4) The red LED light only stays on or flashes when the battery is connected, and does not
light up when the battery is not connected.
