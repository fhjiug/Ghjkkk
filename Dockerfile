# Use Ubuntu 22.04 as the base image
FROM ubuntu:22.04

# Avoid interactive prompts during package installation
ENV DEBIAN_FRONTEND=noninteractive

# Install essential packages, sudo, qemu, and cleanup
RUN apt-get update && \
    apt-get install -y \
        sudo \
        curl \
        unzip \
        qemu-system-x86 \
        build-essential \
        gnupg \
        software-properties-common \
        ca-certificates \
        git \
        wget \
        lsb-release && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Install Node.js (required for Code Server)
RUN curl -fsSL https://deb.nodesource.com/setup_14.x | bash - && \
    apt-get install -y nodejs && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Install Code Server
RUN curl -fsSL https://code-server.dev/install.sh | sh

# Expose port for Code Server
EXPOSE 8080

# Set a non-root user for Code Server (optional but recommended)
RUN useradd -m coder && echo "coder ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers
USER coder
WORKDIR /home/coder

# Start Code Server with no authentication and accessible externally
CMD ["code-server", "--auth", "none", "--host", "0.0.0.0", "--bind-addr", "0.0.0.0:8080"]
