# 3.35. Method to view SoC chip serial number


The command to check the chip serial number is as follows. Each chip has a different
serial number, so it can be used to distinguish multiple development boards.

```console
orangepi@orangepi:~$ sudo dmidecode -t processor | grep Serial
Serial Number: 00200C030491CD91
```

