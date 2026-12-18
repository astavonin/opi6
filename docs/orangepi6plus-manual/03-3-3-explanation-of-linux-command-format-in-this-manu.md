# 3.3. Explanation of Linux Command Format in This Manual


1) All commands that need to be entered in the Linux system in this manual will be
enclosed in the boxes below.

As shown below, the content in the yellow box represents the content that needs
special attention, except for the commands inside.

2) The prompt type description before the command.
a. The prompt in front of the command refers to the content in the red part of the
box below, which is not part of Linux commands. Therefore, when entering
commands in the Linux system, please do not also enter the content in the red
font.

```console
orangepi@orangepi:~$ sudo apt update
root@orangepi:~# vim /boot/boot.cmd
test@test:~$ ssh root@192.168.1.xxx
root@test:~# ls
```

b. root@orangepi:~$ The prompt indicates that this command was entered in the
Linux system of the development board , and the $ at the end of the prompt
indicates that the current user of the system is a regular user. When executing
privileged commands, sudo needs to be added.
c. root@orangepi:~# The prompt indicates that this command was entered in the
Linux system of the development board , and the # at the end of the prompt
indicates that the current user of the system is the root user and can execute any
desired command.
d. test@test:~$ The prompt indicates that this command was entered on an Ubuntu
PC or Ubuntu virtual machine, not on the Linux system of the development
board. The $ at the end of the prompt indicates that the current system user is a
regular user, and when executing privileged commands, sudo needs to be added.
e. root@test:~# The prompt indicates that this command was entered on an
Ubuntu PC or Ubuntu virtual machine, not on the Linux system of the
development board. The # at the end of the prompt indicates that the current
system user is the root user and can execute any command they want.

3) What are the commands that need to be entered?
a. As shown below, the bold black part represents the commands that need to be
inputted, and the content below the commands is the output (some commands
have output, while others may not). This part of the content does not need to be
inputted.

```console
root@orangepi:~# cat /boot/GRUB/GRUB.CFG
et debug=loader,mm
set term=vt100
set default="0"
set timeout=2
......
```

b. As shown below, some commands that cannot be written on one line will be
moved to the next line, and any black and bold parts are commands that need to
be entered. When these commands are inputted on a single line, the '\' at the end
of each line needs to be removed, which is not part of the command. Also,
different parts of the command have spaces, please don't miss them.

```console
orangepi@orangepi:~$ echo \
"deb [arch=$(dpkg --print-architecture) \
signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] \
https://download.docker.com/linux/debian \
$(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
```

