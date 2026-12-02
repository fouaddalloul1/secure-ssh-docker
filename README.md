
# Secure SSH Server with Docker

A containerized SSH server built using Ubuntu 20.04,
OpenSSH, and Docker Compose.

This project demonstrates secure SSH configuration,
public-key authentication, persistent host keys,
and automated security verification.

## Architecture

SSH Client (SEED Ubuntu)
        |
        | SSH / TCP Port 2223
        v
127.0.0.1:2223
        |
        | Docker Port Mapping
        v
SSH Container (Port 22)
        |
        | OpenSSH Server
        v
User: sshstudent

## Security Features

- Public-key authentication enabled
- Password authentication disabled
- Root login disabled
- SSH access restricted to sshstudent
- X11 forwarding disabled
- TCP forwarding disabled
- SSH agent forwarding disabled
- Host port bound to localhost
- Persistent SSH host keys using a Docker volume
- Read-only authorized_keys bind mount

## Project Structure

- Dockerfile — Builds the SSH server image
- docker-compose.yml — Defines the container
- ssh/99-hardening.conf — SSH security configuration
- scripts/start-sshd.sh — Container startup script
- tests/test_ssh_security.sh — Automated security tests
- keys/authorized_keys — Authorized public keys (local only)

## Requirements

- Docker
- Docker Compose
- OpenSSH client
- An SSH public/private key pair

## Setup

### 1. Generate a client SSH key

ssh-keygen -t ed25519 -a 100 \
  -f ~/.ssh/id_ed25519_ssh_portfolio

### 2. Configure authorized keys

mkdir -p keys

cp ~/.ssh/id_ed25519_ssh_portfolio.pub \
  keys/authorized_keys

### 3. Build and start the container

docker-compose up -d --build

### 4. Connect to the SSH server

ssh -i ~/.ssh/id_ed25519_ssh_portfolio \
  -o IdentitiesOnly=yes \
  -o PasswordAuthentication=no \
  -p 2223 sshstudent@127.0.0.1

The SSH service is intentionally accessible only
from the Docker host's loopback interface.

## Automated Security Testing

Run:

./tests/test_ssh_security.sh

The test suite verifies:

1. Container running status
2. SSH configuration validity
3. Root login restrictions
4. Password authentication restrictions
5. Public-key authentication
6. Keyboard-interactive authentication restrictions
7. Allowed SSH users
8. Localhost port binding

Verified result: 8 passed, 0 failed.

## Persistence Testing

The SSH host private key is stored in a Docker
named volume mounted at /etc/ssh/hostkeys.

Recreate the container using:

docker-compose up -d --force-recreate

The SSH host key fingerprint remained unchanged
after container recreation.

SSH public-key authentication also continued
to work after recreation.

## Security Notes

- Never commit private SSH keys.
- The keys/ directory is excluded from Git.
- The SSH server is bound to 127.0.0.1.
- The project is intended for educational use.
- Configuration testing is not a full security audit.

## Technologies

Docker, Docker Compose, Ubuntu 20.04,
OpenSSH, Bash, Linux.

