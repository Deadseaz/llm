#!/bin/bash

# UI Setup Script with Context7, Puppeteer, Playwright, and MCP Server Integration

# Install required dependencies
echo "Installing UI dependencies..."
sudo apt-get update && \
sudo apt-get install -y \
    nodejs \
    npm \
    chromium-browser \
    && rm -rf /var/lib/apt/lists/*

# Install Node.js packages
echo "Installing Node.js packages..."
npm install -g context7 puppeteer playwright

# Create UI directory
echo "Creating UI directory..."
sudo mkdir -p /opt/llm-ui
sudo chown -R llm:llm /opt/llm-ui
sudo chmod 750 /opt/llm-ui

# Copy UI files
echo "Copying UI files..."
sudo cp -r ui/ /opt/llm-ui/
sudo cp -r scripts/ /opt/llm-ui/
sudo cp README.md /opt/llm-ui/

# Set up environment configuration
echo "Configuring environment..."
sudo tee /opt/llm-ui/.env > /dev/null <<EOL
# UI Environment Configuration
UI_DIR=/opt/llm-ui
CONFIG_DIR=/etc/llm-config
EXTENSION_DIR=/opt/llm-extensions
MARKETPLACE_URL=https://marketplace.llm-system.com
SECURITY_KEY=$(openssl rand -hex 32)
CLOUDFLARE_API_KEY=<YOUR_CLOUDFLARE_API_KEY>
LLM_USER=llm
LLM_GROUP=llm
EOL

# Set up UI script
echo "Creating UI script..."
sudo tee /opt/llm-ui/start-ui.sh > /dev/null <<EOL
#!/bin/bash

# Comprehensive UI Script with Context7, Puppeteer, Playwright, and MCP Server Integration

# Source environment configuration
source /opt/llm-ui/.env

# Start Context7 UI
echo "Starting Context7 UI..."
context7 start --port 8080 --config /opt/llm-ui/config.json &

# Start Puppeteer and Playwright services
echo "Starting Puppeteer and Playwright services..."
puppeteer start --port 8081 --config /opt/llm-ui/puppeteer.json &
playwright start --port 8082 --config /opt/llm-ui/playwright.json &

# Start MCP Server Marketplace
echo "Starting MCP Server Marketplace..."
mcp-server start --port 8083 --config /opt/llm-ui/mcp.json &

# Start SSH terminal integration
echo "Starting SSH terminal integration..."
sudo systemctl start ssh

# Start real-time data service
echo "Starting real-time data service..."
sudo systemctl start realtime-data

# Start file browser service
echo "Starting file browser service..."
sudo systemctl start file-browser

echo "Comprehensive UI with Context7, Puppeteer, Playwright, and MCP Server integration complete!"
EOL

# Make UI script executable
sudo chmod +x /opt/llm-ui/start-ui.sh

echo "Comprehensive UI package with Context7, Puppeteer, Playwright, and MCP Server integration setup complete!"
echo "Run /opt/llm-ui/start-ui.sh to start the UI"