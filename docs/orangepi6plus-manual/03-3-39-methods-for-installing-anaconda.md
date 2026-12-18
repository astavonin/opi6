# 3.39. Methods for Installing Anaconda


1) To download the installation script for Anaconda3, please open the link below in your
browser and download it directly.
a. The download link for version X86_64 is shown below. This version needs to be
installed on X86_64 computers.
https://mirror.tuna.tsinghua.edu.cn/anaconda/archive/Anaconda3-2025.06-1-Linux-x86_64.sh
b. The download link for AARCH64 version is shown below. This version needs to
be installed on the Linux system of the development board.
https://mirror.tuna.tsinghua.edu.cn/anaconda/archive/Anaconda3-2025.06-1-Linux-aarch64.sh

2) Add execution permissions to the Anaconda3 installation script.

```console
test@test:~$ chmod +x Anaconda3*Linux*.sh
```


3) Run the installation script for Anaconda3.

```console
test@test:~$ ./Anaconda3*Linux*.sh
```

4) Then press Enter to view the license agreement, and enter yes to accept the
agreement.
Welcome to Anaconda3 2025.06-1

In order to continue the installation process, please review the license
agreement.
Please, press ENTER to continue
>>>
By continuing installation, you hereby consent to the Anaconda Terms of Service
available at https://anaconda.com/legal.

Do you accept the license terms? [yes|no]
>>> yes

5) Continuing to press enter will install Anaconda in the anaconda3 folder of the home
directory by default. You can also specify different installation locations here.
Anaconda3 will now be installed into this location:
/home/test/anaconda3

- Press ENTER to confirm the location
- Press CTRL-C to abort the installation
- Or specify a different location below

[/home/test/anaconda3] >>>

6) Enter yes to have the installation program initialize Anaconda3.
Do you wish to update your shell profile to automatically initialize conda?
This will activate conda on startup and change the command prompt when activated.
If you'd prefer that conda's base environment not be activated on startup,
run the following command when conda is activated:

conda config --set auto_activate_base false

You can undo this by running `conda init --reverse $SHELL`? [yes|no]
[no] >>> yes

7) Then reopen a terminal and if you can see the (base) prompt, it means Conda has been
successfully installed and the base environment has been activated.
(base) test@test:~$

8) The command to view the conda version is as follows:
(base) test@test:~$ conda --version
conda 25.5.1

9) The command to exit the current environment and return to the default system
environment is as follows:
(base) test@test:~$ conda deactivate

1) The steps to create different Python environments are as follows:
a. The basic syntax of the command is as follows:
conda create -n environment name python=version number
b. For example, the command to create a new environment for Python3.10 is as
follows:
(base) test@test:~$ conda create -n py310 python=3.10
......
Proceed ([y]/n)? y

Downloading and Extracting Packages:

Preparing transaction: done
Verifying transaction: done
Executing transaction: done
#

```console
# To activate this environment, use
#
# $ conda activate py310
#
# To deactivate an active environment, use
#
# $ conda deactivate
```

c. The command to activate the py310 environment is as follows:
(base) test@test:~$ conda activate py310
d. After activation, you can see the prompt for (py310) .
(py310) test@test:~$
e. Verify Python version.
(py310) test@test:~$ python3 --version
Python 3.10.19
f. Run the following command to set the system to default to the py310
environment.
(py310) orangepi@orangepi:~$ echo "conda activate py310" >> ~/.bashrc
