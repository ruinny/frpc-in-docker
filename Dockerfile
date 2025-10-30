FROM alpine:3.19

LABEL maintainer="ruiny <anyzdm@gmail.com>"
LABEL description="Lightweight frpc (Fast Reverse Proxy Client) on Alpine Linux"

ARG FRP_VERSION=0.59.0
ARG TARGETARCH=amd64

RUN apk add --no-cache wget ca-certificates && \
    wget --no-check-certificate -O frp.tar.gz \
    "https://github.com/fatedier/frp/releases/download/v${FRP_VERSION}/frp_${FRP_VERSION}_linux_${TARGETARCH}.tar.gz" && \
    tar -xzf frp.tar.gz && \
    mkdir -p /var/frp /var/frp/log /var/frp/conf && \
    mv "frp_${FRP_VERSION}_linux_${TARGETARCH}/frpc" /var/frp/ && \
    rm -rf frp.tar.gz "frp_${FRP_VERSION}_linux_${TARGETARCH}" && \
    apk del wget && \
    adduser -D -h /var/frp -s /sbin/nologin frpc && \
    chown -R frpc:frpc /var/frp

WORKDIR /var/frp

USER frpc

VOLUME ["/var/frp/conf", "/var/frp/log"]

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD pgrep frpc || exit 1

ENTRYPOINT ["./frpc", "-c", "conf/frpc.ini"]
