#!/bin/bash

# SSH setup script for Local LLM Development Environment

# Configure SSH access
echo "Configuring SSH access..."
sudo mkdir -p /var/run/sshd
sudo sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config
sudo sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config

# Generate SSH keys if they don't exist
if [ ! -f /root/.ssh/id_rsa ]; then
    echo "Generating SSH keys..."
    ssh-keygen -t rsa -b 4096 -f /root/.ssh/id_rsa -N ""
fi

# Set up authorized keys
if [ ! -f /root/.ssh/authorized_keys ]; then
    echo "Setting up authorized keys..."
    cat /root/.ssh/id_rsa.pub >> /root/.ssh/authorized_keys
fi

# Restart SSH service
echo "Restarting SSH service..."
sudo systemctl restart ssh

echo "SSH setup complete!"
echo "SSH access available on port 22"