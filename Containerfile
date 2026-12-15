FROM quay.io/crunchtools/ubi10-httpd:latest

# The base still carries httpd 2.4.63-13.el10_2.8 and mod_http2 2.0.29-5.el10_3.1,
# both hit by CVE-2026-137827 (Critical), which fails the image scan. Pin the
# fixed builds exactly (S1); drop this once ubi10-httpd ships them.
ARG HTTPD_EVR=2.4.63-13.el10_3.9
ARG MOD_HTTP2_EVR=2.0.29-5.el10_3.2
RUN dnf -y upgrade httpd-${HTTPD_EVR} httpd-core-${HTTPD_EVR} \
      httpd-tools-${HTTPD_EVR} httpd-filesystem-${HTTPD_EVR} \
      mod_lua-${HTTPD_EVR} mod_http2-${MOD_HTTP2_EVR} \
 && dnf clean all

LABEL maintainer="fatherlinux <scott.mccarty@crunchtools.com>"
LABEL description="Lean reverse proxy — mod_ssl on ubi10-httpd"

# mod_ssl available in UBI repos — no RHSM needed
RUN dnf install -y --nodocs \
      mod_ssl-${HTTPD_EVR} \
    && dnf clean all

# Remove default ssl.conf — vhost config is bind-mounted at runtime
RUN rm -f /etc/httpd/conf.d/ssl.conf

EXPOSE 80 443
