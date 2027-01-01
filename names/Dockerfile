# The image both computers start from: Ubuntu with the ip tool, dnsmasq (the DHCP and DNS server), dhclient to ask for an address, dig to ask for a name, and the packet recorder tcpdump.
FROM ubuntu:26.04@sha256:a8417def3fc37c2d8cf513fe69ef871d415a45a27847779fae461c5047710edd
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends iproute2 dnsmasq isc-dhcp-client bind9-dnsutils procps tcpdump \
 && rm -rf /var/lib/apt/lists/*
# Nothing runs by itself: compose.yaml says what each computer does.
CMD ["sleep", "infinity"]
