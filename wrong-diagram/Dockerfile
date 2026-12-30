# The image all four computers start from: Ubuntu with the ip and ping tools, and a small web server for "web".
FROM ubuntu:26.04@sha256:a8417def3fc37c2d8cf513fe69ef871d415a45a27847779fae461c5047710edd
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends iproute2 iputils-ping nginx \
 && rm -rf /var/lib/apt/lists/*
# Nothing runs by itself: each computer only waits for your commands.
CMD ["sleep", "infinity"]
