#!/bin/bash

# Comprehensive Deployment Script with Enhanced Cloudflare .env Management

# Set up environment variables
export DEPLOY_DIR=/opt/llm-deployment
export CONFIG_DIR=/etc/llm-config
export EXTENSION_DIR=/opt/llm-extensions
export MARKETPLACE_URL=https://marketplace.llm-system.com
export SECURITY_KEY=$(openssl rand -hex 32)
export CLOUDFLARE_API_KEY=<YOUR_CLOUDFLARE_API_KEY>

# Create deployment directory
echo "Creating deployment directory..."
sudo mkdir -p $DEPLOY_DIR
sudo chown -R llm:llm $DEPLOY_DIR
sudo chmod 750 $DEPLOY_DIR

# Create configuration directory
echo "Creating configuration directory..."
sudo mkdir -p $CONFIG_DIR
sudo chown -R llm:llm $CONFIG_DIR
sudo chmod 750 $CONFIG_DIR

# Create extension directory
echo "Creating extension directory..."
sudo mkdir -p $EXTENSION_DIR
sudo chown -R llm:llm $EXTENSION_DIR
sudo chmod 750 $EXTENSION_DIR

# Copy all necessary files
echo "Copying deployment files..."
sudo cp -r docker/ $DEPLOY_DIR/
sudo cp -r scripts/ $DEPLOY_DIR/
sudo cp README.md $DEPLOY_DIR/

# Set up environment configuration
echo "Configuring environment..."
sudo tee $CONFIG_DIR/env.conf > /dev/null <<EOL
# Environment Configuration
DEPLOY_DIR=$DEPLOY_DIR
CONFIG_DIR=$CONFIG_DIR
EXTENSION_DIR=$EXTENSION_DIR
MARKETPLACE_URL=$MARKETPLACE_URL
SECURITY_KEY=$SECURITY_KEY
CLOUDFLARE_API_KEY=$CLOUDFLARE_API_KEY
LLM_USER=llm
LLM_GROUP=llm
EOL

# Set up centralized Cloudflare configuration
echo "Creating centralized Cloudflare configuration..."
sudo tee $CONFIG_DIR/cloudflare.conf > /dev/null <<EOL
# Cloudflare Configuration
CLOUDFLARE_API_KEY=$CLOUDFLARE_API_KEY
CLOUDFLARE_ACCOUNT_ID=\$(curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts | jq -r '.result[0].id')
CLOUDFLARE_D1_DATABASE_ID=\$(curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/d1/databases | jq -r '.result[0].id')
CLOUDFLARE_VECTOR_INDEX_ID=\$(curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/vector/indexes | jq -r '.result[0].id')
CLOUDFLARE_KV_NAMESPACE_ID=\$(curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/kv/namespaces | jq -r '.result[0].id')
CLOUDFLARE_WORKER_SCRIPT_ID=\$(curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/workers/scripts | jq -r '.result[0].id')
CLOUDFLARE_TUNNEL_ID=\$(curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/tunnels | jq -r '.result[0].id')
CLOUDFLARE_RAG_CONFIG_ID=\$(curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/rag/configs | jq -r '.result[0].id')
CLOUDFLARE_ZERO_TRUST_CONFIG_ID=\$(curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/zero_trust/configs | jq -r '.result[0].id')
EOL

# Set up .env file for Cloudflare integrations
echo "Creating .env file for Cloudflare integrations..."
sudo tee $DEPLOY_DIR/.env > /dev/null <<EOL
# Cloudflare Environment Variables
CLOUDFLARE_API_KEY=$CLOUDFLARE_API_KEY
CLOUDFLARE_ACCOUNT_ID=\$(curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts | jq -r '.result[0].id')
CLOUDFLARE_D1_DATABASE_ID=\$(curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/d1/databases | jq -r '.result[0].id')
CLOUDFLARE_VECTOR_INDEX_ID=\$(curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/vector/indexes | jq -r '.result[0].id')
CLOUDFLARE_KV_NAMESPACE_ID=\$(curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/kv/namespaces | jq -r '.result[0].id')
CLOUDFLARE_WORKER_SCRIPT_ID=\$(curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/workers/scripts | jq -r '.result[0].id')
CLOUDFLARE_TUNNEL_ID=\$(curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/tunnels | jq -r '.result[0].id')
CLOUDFLARE_RAG_CONFIG_ID=\$(curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/rag/configs | jq -r '.result[0].id')
CLOUDFLARE_ZERO_TRUST_CONFIG_ID=\$(curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/zero_trust/configs | jq -r '.result[0].id')
EOL

# Set up deployment script
echo "Creating deployment script..."
sudo tee $DEPLOY_DIR/deploy.sh > /dev/null <<EOL
#!/bin/bash

# Comprehensive Deployment Script with Enhanced Cloudflare .env Management

# Source environment configuration
source $CONFIG_DIR/env.conf
source $CONFIG_DIR/cloudflare.conf
source $DEPLOY_DIR/.env

# Run all setup scripts
for script in $DEPLOY_DIR/scripts/*.sh; do
    echo "Running \$script..."
    sudo -u \$LLM_USER \$script
done

# Sync with extension marketplace securely
echo "Syncing with extension marketplace securely..."
sudo -u \$LLM_USER curl -s -H "Authorization: Bearer \$SECURITY_KEY" \$MARKETPLACE_URL/extensions.json -o \$EXTENSION_DIR/extensions.json
for ext in \$(jq -r '.extensions[]' \$EXTENSION_DIR/extensions.json); do
    echo "Installing extension \$ext securely..."
    sudo -u \$LLM_USER curl -s -H "Authorization: Bearer \$SECURITY_KEY" \$MARKETPLACE_URL/\$ext/install.sh -o \$EXTENSION_DIR/\$ext/install.sh
    sudo -u \$LLM_USER \$EXTENSION_DIR/\$ext/install.sh
done

# Configure Cloudflare resources using centralized configuration
echo "Configuring Cloudflare resources..."
sudo -u \$LLM_USER curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/d1/databases/\$CLOUDFLARE_D1_DATABASE_ID/tables -o \$DEPLOY_DIR/cloudflare-d1-tables.json
sudo -u \$LLM_USER curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/d1/databases/\$CLOUDFLARE_D1_DATABASE_ID/queries -o \$DEPLOY_DIR/cloudflare-d1-queries.json

sudo -u \$LLM_USER curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/vector/indexes/\$CLOUDFLARE_VECTOR_INDEX_ID/embeddings -o \$DEPLOY_DIR/cloudflare-vector-embeddings.json
sudo -u \$LLM_USER curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/vector/indexes/\$CLOUDFLARE_VECTOR_INDEX_ID/queries -o \$DEPLOY_DIR/cloudflare-vector-queries.json

sudo -u \$LLM_USER curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/kv/namespaces/\$CLOUDFLARE_KV_NAMESPACE_ID/bulk -o \$DEPLOY_DIR/cloudflare-kv-bulk.json
sudo -u \$LLM_USER curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/kv/namespaces/\$CLOUDFLARE_KV_NAMESPACE_ID/keys -o \$DEPLOY_DIR/cloudflare-kv-keys.json

# Configure Cloudflare Auto RAG features
echo "Configuring Cloudflare Auto RAG features..."
sudo -u \$LLM_USER curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/rag/configs/\$CLOUDFLARE_RAG_CONFIG_ID/indexes -o \$DEPLOY_DIR/cloudflare-rag-indexes.json
sudo -u \$LLM_USER curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/rag/configs/\$CLOUDFLARE_RAG_CONFIG_ID/queries -o \$DEPLOY_DIR/cloudflare-rag-queries.json
sudo -u \$LLM_USER curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/rag/configs/\$CLOUDFLARE_RAG_CONFIG_ID/responses -o \$DEPLOY_DIR/cloudflare-rag-responses.json

# Enhanced Cloudflare Tunnel configurations
echo "Configuring enhanced Cloudflare Tunnel..."
sudo -u \$LLM_USER curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/tunnels/\$CLOUDFLARE_TUNNEL_ID/routes -o \$DEPLOY_DIR/cloudflare-tunnel-routes.json
sudo -u \$LLM_USER curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/tunnels/\$CLOUDFLARE_TUNNEL_ID/security -o \$DEPLOY_DIR/cloudflare-tunnel-security.json
sudo -u \$LLM_USER curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/tunnels/\$CLOUDFLARE_TUNNEL_ID/logs -o \$DEPLOY_DIR/cloudflare-tunnel-logs.json

# Enhanced Cloudflare Worker configurations
echo "Configuring enhanced Cloudflare Workers..."
sudo -u \$LLM_USER curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/workers/scripts/\$CLOUDFLARE_WORKER_SCRIPT_ID -o \$DEPLOY_DIR/cloudflare-workers.json
sudo -u \$LLM_USER curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/workers/scripts/\$CLOUDFLARE_WORKER_SCRIPT_ID/routes -o \$DEPLOY_DIR/cloudflare-worker-routes.json
sudo -u \$LLM_USER curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/workers/scripts/\$CLOUDFLARE_WORKER_SCRIPT_ID/env -o \$DEPLOY_DIR/cloudflare-worker-env.json
sudo -u \$LLM_USER curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/workers/scripts/\$CLOUDFLARE_WORKER_SCRIPT_ID/logs -o \$DEPLOY_DIR/cloudflare-worker-logs.json

# Enhanced Cloudflare Zero Trust configurations
echo "Configuring enhanced Cloudflare Zero Trust..."
sudo -u \$LLM_USER curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/zero_trust/configs/\$CLOUDFLARE_ZERO_TRUST_CONFIG_ID/policies -o \$DEPLOY_DIR/cloudflare-zero-trust-policies.json
sudo -u \$LLM_USER curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/zero_trust/configs/\$CLOUDFLARE_ZERO_TRUST_CONFIG_ID/device_posture -o \$DEPLOY_DIR/cloudflare-zero-trust-device-posture.json
sudo -u \$LLM_USER curl -s -H "Authorization: Bearer \$CLOUDFLARE_API_KEY" https://api.cloudflare.com/client/v4/accounts/\$CLOUDFLARE_ACCOUNT_ID/zero_trust/configs/\$CLOUDFLARE_ZERO_TRUST_CONFIG_ID/identity_verification -o \$DEPLOY_DIR/cloudflare-zero-trust-identity-verification.json

# Start all services securely
echo "Starting services securely..."
sudo systemctl start llm-control
sudo systemctl start mcp-server
sudo systemctl start cockpit.socket
sudo systemctl start prometheus-node-exporter
sudo systemctl start supervisor

# Verify deployment securely
echo "Verifying deployment securely..."
sudo -u \$LLM_USER $DEPLOY_DIR/scripts/auto-detect.sh
sudo -u \$LLM_USER $DEPLOY_DIR/scripts/admin-tools.sh
sudo -u \$LLM_USER $DEPLOY_DIR/scripts/llm-control.sh

echo "Comprehensive deployment with enhanced Cloudflare .env management complete!"
EOL

# Make deployment script executable
sudo chmod +x $DEPLOY_DIR/deploy.sh

echo "Comprehensive deployment package with enhanced Cloudflare .env management setup complete!"
echo "Run $DEPLOY_DIR/deploy.sh to deploy the full system securely"