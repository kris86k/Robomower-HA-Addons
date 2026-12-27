FROM ghcr.io/home-assistant/base-debian:trixie

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl jq tar gzip passwd util-linux \
    python3 python3-pip python3-venv \
    libicu-dev libssl-dev libkrb5-3 zlib1g liblttng-ust1t64 \
    && rm -rf /var/lib/apt/lists/*

COPY run.sh /run.sh
RUN chmod a+x /run.sh

CMD ["/run.sh"]
