#!/bin/bash

# VPN setup script for Local LLM Development Environment

# Install WireGuard
echo "Installing WireGuard..."
sudo apt-get update && \
sudo apt-get install -y wireguard resolvconf

# Generate keys
echo "Generating WireGuard keys..."
mkdir -p /etc/wireguard
wg genkey | sudo tee /etc/wireguard/private.key | wg pubkey | sudo tee /etc/wireguard/public.key > /dev/null

# Create configuration file
echo "Creating WireGuard configuration..."
sudo tee /etc/wireguard/wg0.conf > /dev/null <<EOL
[Interface]
PrivateKey = $(sudo cat /etc/wireguard/private.key)
Address = 10.0.0.1/24
ListenPort = 51820
PostUp = iptables -A FORWARD -i wg0 -j ACCEPT; iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
PostDown = iptables -D FORWARD -i wg0 -j ACCEPT; iptables -t nat -D POSTROUTING -o eth0 -j MASQUERADE

[Peer]
PublicKey = <CLIENT_PUBLIC_KEY>
AllowedIPs = 10.0.0.2/32
EOL

# Enable IP forwarding
echo "Enabling IP forwarding..."
sudo sysctl -w net.ipv4.ip_forward=1
echo "net.ipv4.ip_forward=1" | sudo tee -a /etc/sysctl.conf > /dev/null

# Start WireGuard service
echo "Starting WireGuard service..."
sudo systemctl enable wg-quick@wg0
sudo systemctl start wg-quick@wg0

echo "VPN setup complete!"
echo "Please configure client devices with the following public key:"
sudo cat /etc/wireguard/public.key