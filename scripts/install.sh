#!/bin/bash

# Installation script for Local LLM Development Environment

# Run system detection first
./scripts/auto-detect.sh || exit 1

# Install Docker if not found
if ! which docker > /dev/null; then
    echo "Installing Docker..."
    curl -fsSL https://get.docker.com | sh
    sudo usermod -aG docker $USER
fi

# Install Ollama if not found
if ! which ollama > /dev/null; then
    echo "Installing Ollama..."
    curl -fsSL https://ollama.ai/install.sh | sh
fi

# Install required packages
echo "Installing system packages..."
sudo apt-get update && \
sudo apt-get install -y \
    curl \
    git \
    openssh-server \
    sudo \
    vim \
    && rm -rf /var/lib/apt/lists/*

# Set up SSH access
echo "Configuring SSH..."
sudo mkdir -p /var/run/sshd
sudo sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config
sudo sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config
sudo systemctl restart ssh

echo "Installation complete!"
echo "Please log out and back in for Docker group changes to take effect"