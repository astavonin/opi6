# 3.18. Test of some programming languages supported by

Linux system

### 3.18.1. Debian Bookworm System

1) Debian Bookworm is installed with the gcc compilation tool chain by default, which
can compile C language programs directly in the Linux system of the development board.
a. The version of gcc is as follows ：

```console
orangepi@orangepi:~$ gcc --version
gcc (Debian 12.2.0-14+deb12u1) 12.2.0
Copyright (C) 2022 Free Software Foundation, Inc.
```

This is free software; see the source for copying conditions. There is NO
warranty; not even for MERCHANTABILITY or FITNESS FOR A PARTICULAR
PURPOSE.
b. Write the hello_world.c program in C language 。

```console
orangepi@orangepi:~$ vim hello_world.c
#include <stdio.h>
```


int main(void)
{
printf("Hello World!\n");

return 0;
}
c. Then compile and run hello_world.c 。

```console
orangepi@orangepi:~$ gcc -o hello_world hello_world.c
orangepi@orangepi:~$ ./hello_world
Hello World!
```

2) Debian Bookworm has Python 3 installed by default.
a. The specific Python versions are as follows ：

```console
orangepi@orangepi:~$ python3
Python 3.11.2 (main, Apr 28 2025, 14:11:48) [GCC 12.2.0] on linux
Type "help", "copyright", "credits" or "license" for more information.
>>>
Use the Ctrl+D shortcut key to exit Python's interactive mode.
```

b. Write the hello_world.py program in Python.

```console
orangepi@orangepi:~$ vim hello_world.py
print('Hello World!')
```

c. The result of running hello_world.py is as follows ：

```console
orangepi@orangepi:~$ python3 hello_world.py
Hello World!
```


3) Debian Bookworm does not have Java compilation tools and runtime environment
installed by default.
a. You can use the following command to install openjdk. The latest version in
Debian Bookworm is openjdk-17.

```console
orangepi@orangepi:~$ sudo apt install -y openjdk-17-jdk
```

b. After installation, you can check the Java version.

```console
orangepi@orangepi:~$ java --version
openjdk 17.0.16 2025-07-15
OpenJDK Runtime Environment (build 17.0.16+8-Debian-1deb12u1)
OpenJDK 64-Bit Server VM (build 17.0.16+8-Debian-1deb12u1, mixed mode, sharing)
```

c. Write the Java version of hello_world.java

```console
orangepi@orangepi:~$ vim hello_world.java
public class hello_world
{
public static void main(String[] args)
{
System.out.println("Hello World!");
}
}
```

d. Then compile and run hello_world.java

```console
orangepi@orangepi:~$ javac hello_world.java
orangepi@orangepi:~$ java hello_world
Hello World!
```


### 3.18.2. Ubuntu Noble System

1) Ubuntu Noble comes with the gcc compilation toolchain installed by default, which
allows for the direct compilation of C language programs on the Linux system of the
development board.
a. The version of gcc is as follows:

```console
orangepi@orangepi:~$ gcc --version
gcc (Ubuntu 13.3.0-6ubuntu2~24.04) 13.3.0
Copyright (C) 2023 Free Software Foundation, Inc.
```

This is free software; see the source for copying conditions. There is NO
warranty; not even for MERCHANTABILITY or FITNESS FOR A PARTICULAR
PURPOSE.
b. Write C language program called hello_world.c .

```console
orangepi@orangepi:~$ vim hello_world.c
#include <stdio.h>
```


int main(void)
{
printf("Hello World!\n");

return 0;
}
c. Then compile and run hello_world.c 。

```console
orangepi@orangepi:~$ gcc -o hello_world hello_world.c
orangepi@orangepi:~$ ./hello_world
Hello World!
```


2) Ubuntu Noble comes with Python3 installed by default.
a. The specific version of Python is as follows:

```console
orangepi@orangepi:~$ python3
Python 3.12.3 (main, Nov 6 2025, 13:44:16) [GCC 13.3.0] on linux
Type "help", "copyright", "credits" or "license" for more information.
>>>
Use the Ctrl+D shortcut key to exit python's interactive mode.
```

b. Write the hello_world.py program in Python language.

```console
orangepi@orangepi:~$ vim hello_world.py
print('Hello World!')
```

c. The result of running hello_world.py is as follows:

```console
orangepi@orangepi:~$ python3 hello_world.py
Hello World!
```


3) Ubuntu Noble does not have Java compilation tools and runtime environment installed
by default.
a. You can use the following command to install openjdk, the latest version in
Ubuntu Noble is openjdk-25.

```console
orangepi@orangepi:~$ sudo apt install -y openjdk-25-jdk
```

b. After installation, you can check the version of Java.

```console
orangepi@orangepi:~$ java --version
openjdk 25.0.1 2025-10-21
OpenJDK Runtime Environment (build 25.0.1+8-Ubuntu-124.04)
OpenJDK 64-Bit Server VM (build 25.0.1+8-Ubuntu-124.04, mixed mode, sharing)
```

c. Write a Java version of hello_world.java .

```console
orangepi@orangepi:~$ vim hello_world.java
public class hello_world
{
public static void main(String[] args)
{
System.out.println("Hello World!");
}
}
```

d. Then compile and run hello_world.java

```console
orangepi@orangepi:~$ javac hello_world.java
orangepi@orangepi:~$ java hello_world
Hello World!
```

