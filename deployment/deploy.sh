#!/bin/bash

# Frappe LMS Production Deployment Script
# Run this script on your VPS after initial server setup

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration - UPDATE THESE VALUES
DOMAIN="yourdomain.com"
DB_HOST="your-db-host.com"
DB_NAME="your_db_name"
DB_PASSWORD="your_db_password"
ADMIN_PASSWORD="your_admin_password"
EMAIL="your-email@gmail.com"

echo -e "${GREEN}🚀 Starting Frappe LMS Production Deployment${NC}"

# Check if running as frappe user
if [ "$USER" != "frappe" ]; then
    echo -e "${RED}❌ This script must be run as the 'frappe' user${NC}"
    echo "Switch to frappe user: sudo su - frappe"
    exit 1
fi

# Check if bench is installed
if ! command -v bench &> /dev/null; then
    echo -e "${YELLOW}📦 Installing bench...${NC}"
    pip3 install --user frappe-bench
    echo 'export PATH=$PATH:~/.local/bin' >> ~/.bashrc
    source ~/.bashrc
fi

echo -e "${YELLOW}🏗️ Initializing Frappe Bench...${NC}"
# Initialize bench if not exists
if [ ! -d "frappe-bench" ]; then
    bench init frappe-bench --frappe-branch version-15
fi

cd frappe-bench

echo -e "${YELLOW}🌐 Creating site: ${DOMAIN}...${NC}"
# Create site if not exists
if [ ! -d "sites/${DOMAIN}" ]; then
    bench new-site ${DOMAIN} \
        --mariadb-root-password dummy \
        --admin-password ${ADMIN_PASSWORD} \
        --db-host ${DB_HOST} \
        --db-name ${DB_NAME} \
        --db-password ${DB_PASSWORD}
fi

echo -e "${YELLOW}📚 Getting LMS app...${NC}"
# Get LMS app if not exists
if [ ! -d "apps/lms" ]; then
    bench get-app lms https://github.com/frappe/lms
fi

echo -e "${YELLOW}⚙️ Installing LMS app...${NC}"
bench --site ${DOMAIN} install-app lms

echo -e "${YELLOW}🔧 Configuring site...${NC}"
# Set as default site
bench use ${DOMAIN}

# Enable scheduler
bench --site ${DOMAIN} enable-scheduler

# Configure site settings
cat > sites/${DOMAIN}/site_config.json << EOF
{
  "db_name": "${DB_NAME}",
  "db_password": "${DB_PASSWORD}", 
  "db_host": "${DB_HOST}",
  "db_port": 3306,
  "encryption_key": "$(python3 -c 'import secrets; print(secrets.token_hex(32))')",
  "host_name": "https://${DOMAIN}",
  "allow_cors": "*",
  "developer_mode": 0,
  "server_script_enabled": 1,
  "disable_website_cache": 0,
  "redis_cache": "redis://127.0.0.1:6379/1",
  "redis_queue": "redis://127.0.0.1:6379/2",
  "redis_socketio": "redis://127.0.0.1:6379/3"
}
EOF

echo -e "${YELLOW}🏭 Setting up production...${NC}"
# Setup production (requires sudo)
sudo bench setup production frappe --yes

echo -e "${YELLOW}🌐 Setting up nginx...${NC}"
# Setup nginx
sudo bench setup nginx --yes

echo -e "${YELLOW}👨‍💼 Setting up supervisor...${NC}"
# Setup supervisor
sudo bench setup supervisor --yes

echo -e "${YELLOW}🔄 Starting services...${NC}"
# Restart services
sudo supervisorctl reread
sudo supervisorctl reload
sudo systemctl reload nginx

echo -e "${GREEN}✅ Deployment completed successfully!${NC}"
echo -e "${GREEN}🌐 Your site should be available at: https://${DOMAIN}${NC}"
echo -e "${GREEN}👤 Login with: Administrator / ${ADMIN_PASSWORD}${NC}"

echo -e "${YELLOW}📋 Next steps:${NC}"
echo "1. Configure DNS: Point ${DOMAIN} to this server's IP"
echo "2. Setup SSL: sudo certbot --nginx -d ${DOMAIN}"
echo "3. Test the application: https://${DOMAIN}/lms"
echo "4. Deploy frontend to Vercel"
echo ""
echo -e "${GREEN}🎉 Happy coding!${NC}"