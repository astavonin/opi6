# 3.33. How to install Docker


1) The Linux image provided by Orange Pi has Docker pre-installed, but the Docker
service is not enabled by default. The command to enable the Docker service is as
follows:

```console
orangepi@orangepi:~$ sudo systemctl enable docker.service
orangepi@orangepi:~$ sudo systemctl start docker.service
```


2) Then use the following command to test Docker. If hello-world can be run, it means
that Docker can be used normally.

```console
orangepi@orangepi:~$ docker run docker.1ms.run/hello-world
```

Unable to find image 'docker.1ms.run/hello-world:latest' locally
latest: Pulling from hello-world
198f93fd5094: Pull complete
Digest:
sha256:54e66cc1dd1fcb1c3c58bd8017914dbed8701e2d8c74d9262e26bd9cc1642d31
Status: Downloaded newer image for docker.1ms.run/hello-world:latest

Hello from Docker!
This message shows that your installation appears to be working correctly.

To generate this message, Docker took the following steps:
1. The Docker client contacted the Docker daemon.
2. The Docker daemon pulled the "hello-world" image from the Docker Hub.
(arm64v8)
3. The Docker daemon created a new container from that image which runs the
executable that produces the output you are currently reading.
4. The Docker daemon streamed that output to the Docker client, which sent it
to your terminal.

To try something more ambitious, you can run an Ubuntu container with:

```console
$ docker run -it ubuntu bash
Share images, automate workflows, and more with a free Docker ID:
https://hub.docker.com/
```


For more examples and ideas, visit:
https://docs.docker.com/get-started/
