# The image all three computers start from: Ubuntu with the ip tool, curl, the web server nginx, OpenSSL to make the certificates, and the packet recorder tcpdump.
FROM ubuntu:26.04@sha256:a8417def3fc37c2d8cf513fe69ef871d415a45a27847779fae461c5047710edd
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends iproute2 curl nginx openssl ca-certificates tcpdump \
 && rm -rf /var/lib/apt/lists/* \
 && mkdir -p /lab
# Nothing runs by itself: compose.yaml says what each computer does.
CMD ["sleep", "infinity"]
