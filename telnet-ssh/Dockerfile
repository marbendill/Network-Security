# The image all three computers start from: Ubuntu with the ip tool, a Telnet client and server, OpenSSH, and the packet recorder tcpdump.
FROM ubuntu:26.04@sha256:a8417def3fc37c2d8cf513fe69ef871d415a45a27847779fae461c5047710edd
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends iproute2 netbase telnet inetutils-inetd inetutils-telnetd openssh-client openssh-server tcpdump \
 && rm -rf /var/lib/apt/lists/* \
 # no ready-made SSH host keys in the image: the server makes its own when the lab starts
 && rm -f /etc/ssh/ssh_host_*
# Nothing runs by itself: compose.yaml says what each computer does.
CMD ["sleep", "infinity"]
