#!/bin/sh
set -eu

mkdir -p /run/sshd /etc/ssh/hostkeys

if [ ! -s /etc/ssh/hostkeys/ssh_host_ed25519_key ]; then
    ssh-keygen -q -t ed25519 -N '' \
      -f /etc/ssh/hostkeys/ssh_host_ed25519_key
fi

chmod 600 /etc/ssh/hostkeys/ssh_host_ed25519_key

/usr/sbin/sshd -t

exec /usr/sbin/sshd -D -e
