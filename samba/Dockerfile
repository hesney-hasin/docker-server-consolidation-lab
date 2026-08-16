FROM ubuntu:24.04

RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends samba \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -M -U -s /usr/sbin/nologin labuser \
    && printf "labpass123\nlabpass123\n" | smbpasswd -a -s labuser \
    && mkdir -p /srv/share \
    && chown -R labuser:labuser /srv/share

COPY smb.conf /etc/samba/smb.conf

EXPOSE 445

CMD ["smbd", "--foreground", "--no-process-group"]