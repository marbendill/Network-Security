# The image all three computers start from: Ubuntu with the ip tool, iptables for the NAT rule, conntrack to read the table, the packet recorder tcpdump, curl and the web server nginx.
FROM ubuntu:26.04@sha256:a8417def3fc37c2d8cf513fe69ef871d415a45a27847779fae461c5047710edd
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends iproute2 iptables conntrack tcpdump curl nginx \
 && rm -rf /var/lib/apt/lists/*
# Nothing runs by itself: compose.yaml says what each computer does.
CMD ["sleep", "infinity"]
