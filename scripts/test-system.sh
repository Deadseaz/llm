#!/bin/bash

# Comprehensive System Test Script

# Test system requirements
echo "Testing system requirements..."
./scripts/auto-detect.sh || { echo "System requirements test failed"; exit 1; }

# Test Docker installation
echo "Testing Docker installation..."
docker --version || { echo "Docker test failed"; exit 1; }

# Test Ollama installation
echo "Testing Ollama installation..."
ollama --version || { echo "Ollama test failed"; exit 1; }

# Test VPN setup
echo "Testing VPN setup..."
sudo systemctl status wg-quick@wg0 || { echo "VPN test failed"; exit 1; }

# Test SSH access
echo "Testing SSH access..."
ssh localhost echo "SSH test successful" || { echo "SSH test failed"; exit 1; }

# Test LLM control interface
echo "Testing LLM control interface..."
sudo systemctl status llm-control || { echo "LLM control interface test failed"; exit 1; }

# Test admin tools
echo "Testing admin tools..."
htop --version || { echo "Admin tools test failed"; exit 1; }

# Test deployment script
echo "Testing deployment script..."
./scripts/deploy.sh || { echo "Deployment script test failed"; exit 1; }

echo "All system tests completed successfully!"