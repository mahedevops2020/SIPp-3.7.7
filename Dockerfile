# Use Ubuntu as base image
FROM ubuntu:22.04

# Avoid interactive prompts during package installation
ENV DEBIAN_FRONTEND=noninteractive

# Install Python and required dependencies
RUN apt-get update && apt-get install -y \
    python3 \
    python3-pip \
    cmake \
    g++ \
    make \
    git \
    libssl-dev \
    libpcap-dev \
    libncurses-dev \
    && rm -rf /var/lib/apt/lists/*

# Create working directory
WORKDIR /workspace

# Copy the build script and verification script
COPY build_sipp.py /workspace/
COPY verify_build.sh /workspace/

# Make the scripts executable
RUN chmod +x /workspace/build_sipp.py /workspace/verify_build.sh

# Default command
CMD ["/bin/bash"]
