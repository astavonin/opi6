# 3.37. Method for Setting Swap Memory


When the memory required by the application is greater than the physical available
memory of the development board, Swap memory can be used to expand the maximum
memory capacity that the system can use. The method is as follows:

1) Create a swap file, the following command will create a 16GB size swap file, please
modify the capacity size according to your own needs.

```console
orangepi@orangepi:~$ sudo fallocate -l 16G /swapfile
```


If the Swap partition is already enabled and you run the fallback command, the
following error will be reported:
fallocate: fallocate failed: Text file busy

You need to first run the sudo swapoff /swapfile command to close the swap
partition on the system.

Note that before adding Swap memory, please ensure that the remaining space
on the TF card, USB flash drive, or SSD is greater than the Swap memory capacity
that needs to be added.
2) Then modify the file permissions to ensure that only the root user can read and write.

```console
orangepi@orangepi:~$ sudo chmod 600 /swapfile
```


3) Then set this file as a swap space.

```console
orangepi@orangepi:~$ sudo mkswap /swapfile
```


4) Then enable swap.

```console
orangepi@orangepi:~$ sudo swapon /swapfile
```


5) After completing the above steps, the following command can be used to check if the
swap memory has been successfully added.

```console
orangepi@orangepi:~$ free -h
total used free shared buff/cache available
Mem: 15Gi 1.6Gi 9.5Gi 20Mi 4.4Gi 13Gi
Swap: 15Gi 0B 15Gi
```


6) If the swap setting is still valid after restarting, please run the following command to
add the corresponding configuration to the /etc/fstab file.

```console
orangepi@orangepi:~$ echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
```

