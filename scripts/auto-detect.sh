#!/bin/bash

# Auto-detection script for system requirements

# Detect operating system
OS=$(uname -s)
ARCH=$(uname -m)

# Detect available memory
MEMORY=$(grep MemTotal /proc/meminfo | awk '{print $2}')

# Detect storage space
STORAGE=$(df -h / | awk 'NR==2 {print $4}')

# Detect Docker installation
DOCKER=$(which docker)

# Detect Ollama installation
OLLAMA=$(which ollama)

# Output system information
echo "System Detection Report"
echo "----------------------"
echo "Operating System: $OS"
echo "Architecture: $ARCH"
echo "Memory: $((MEMORY / 1024)) MB"
echo "Available Storage: $STORAGE"
echo "Docker Installed: ${DOCKER:-Not Found}"
echo "Ollama Installed: ${OLLAMA:-Not Found}"

# Check system requirements
if [ "$OS" != "Linux" ]; then
    echo "Error: Only Linux systems are supported"
    exit 1
fi

if [ $MEMORY -lt 16000000 ]; then
    echo "Warning: System memory is below recommended 16GB"
fi

if [ "$DOCKER" = "" ]; then
    echo "Error: Docker is required but not installed"
    exit 1
fi

echo "System meets minimum requirements"
exit 0