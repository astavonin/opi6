# 3.42. ROS installation method


### 3.42.1. Ubuntu24.04 Method for Installing ROS 2 Jazzy

1) The install_ros.sh script can be used to install ros2.

```console
orangepi@orangepi:~$ install_ros.sh ros2
```


2) The install_ros.sh script will automatically run the ros2 -h command after installing
ros2. If you can see the print below, it means that ros2 installation is complete.
usage: ros2 [-h] [--use-python-default-buffering] Call `ros2 <command> -h` for more
detailed usage. ...

ros2 is an extensible command-line tool for ROS 2.

options:
-h, --help show this help message and exit
--use-python-default-buffering
Do not force line buffering in stdout and instead use the
python default buffering, which might be
affected by PYTHONUNBUFFERED/-u and depends on
whatever stdout is interactive or not
Commands:
action Various action related sub-commands
bag Various rosbag related sub-commands
component Various component related sub-commands
daemon Various daemon related sub-commands
doctor Check ROS setup and other potential issues
interface Show information about ROS interfaces
launch Run a launch file
lifecycle Various lifecycle related sub-commands
multicast Various multicast related sub-commands
node Various node related sub-commands
param Various param related sub-commands
pkg Various package related sub-commands
run Run a package specific executable
security Various security related sub-commands
service Various service related sub-commands
topic Various topic related sub-commands
wtf Use `wtf` as alias to `doctor`

Call `ros2 <command> -h` for more detailed usage.

3) Then you can use the test_ros.sh script to test whether ROS 2 is successfully installed.
If you can see the print below, it indicates that ROS 2 is running normally.

```console
orangepi@orangepi:~$ test_ros.sh
[INFO] [1767000627.375598445] [talker]: Publishing: 'Hello World: 1'
[INFO] [1767000627.388103956] [listener]: I heard: [Hello World: 1]
[INFO] [1767000628.375458036] [talker]: Publishing: 'Hello World: 2'
[INFO] [1767000628.376547206] [listener]: I heard: [Hello World: 2]
```


4) Open a new terminal on the desktop and run the following command to open rviz2.

```console
orangepi@orangepi:~$ ros2 run rviz2 rviz2
```



![p261](img/p261-2.jpg)

