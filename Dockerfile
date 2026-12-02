FROM ubuntu:20.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y --no-install-recommends openssh-server && \
    useradd -u 1000 -m -s /bin/bash sshstudent && \
    usermod -p 'NP' sshstudent && \
    mkdir -p /run/sshd /etc/ssh/hostkeys /home/sshstudent/.ssh && \
    chown sshstudent:sshstudent /home/sshstudent/.ssh && \
    chmod 700 /home/sshstudent/.ssh && \
    rm -f /etc/ssh/ssh_host_* && \
    rm -rf /var/lib/apt/lists/*

COPY ssh/99-hardening.conf /etc/ssh/sshd_config.d/99-hardening.conf
COPY scripts/start-sshd.sh /usr/local/bin/start-sshd.sh

RUN chmod 755 /usr/local/bin/start-sshd.sh

EXPOSE 22

ENTRYPOINT ["/usr/local/bin/start-sshd.sh"]
