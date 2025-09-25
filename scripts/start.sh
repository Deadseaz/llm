#!/bin/bash

# Start SSH service
service ssh start

# Initialize Ollama
echo "Initializing Ollama..."
ollama serve &

# Set up environment
export PATH=$PATH:/app/scripts

# Start the main application
echo "Starting development environment..."
echo "SSH access available on port 22"
echo "Web interface available on port 8080"
echo "Ollama LLM available on port 11434"

# Keep the container running
tail -f /dev/null