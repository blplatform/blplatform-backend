# 🚀 Quick Start Deployment Guide

For beginners who want to get started quickly without reading the full guide.

## 📋 Prerequisites Checklist

- [ ] Domain name purchased (e.g., from Namecheap)
- [ ] VPS account (Hostinger VPS or DigitalOcean)
- [ ] Managed database account (PlanetScale recommended)
- [ ] Vercel account (free)
- [ ] Basic terminal/command line access

## ⚡ 30-Minute Quick Deploy

### Step 1: Get Your Database (5 minutes)

1. Go to [PlanetScale.com](https://planetscale.com)
2. Sign up with GitHub
3. Create database: "frappe-lms"
4. Copy connection string (save it!)

### Step 2: Setup VPS (10 minutes)

1. **Get VPS**: Hostinger VPS Plan 1 ($5.99/month) with Ubuntu 22.04
2. **Connect via SSH**:
   ```bash
   ssh root@YOUR_VPS_IP
   ```
3. **Run setup commands**:
   ```bash
   # Update system
   apt update && apt upgrade -y
   
   # Install dependencies
   apt install -y curl wget git python3-pip nodejs npm nginx
   npm install -g yarn
   
   # Create frappe user
   useradd -m -s /bin/bash frappe
   usermod -aG sudo frappe
   su - frappe
   ```

### Step 3: Deploy Backend (10 minutes)

1. **Copy deployment script** from `deployment/deploy.sh`
2. **Edit the configuration** at the top of the script:
   ```bash
   DOMAIN="yourdomain.com"
   DB_HOST="your-planetscale-host"
   DB_NAME="your-db-name"
   DB_PASSWORD="your-db-password"
   ```
3. **Run the script**:
   ```bash
   chmod +x deploy.sh
   ./deploy.sh
   ```

### Step 4: Configure DNS (2 minutes)

At your domain provider, add these DNS records:
```
A    yourdomain.com      → YOUR_VPS_IP
A    api.yourdomain.com  → YOUR_VPS_IP
CNAME app.yourdomain.com → cname.vercel-dns.com
```

### Step 5: Setup SSL (2 minutes)

```bash
# On your VPS
sudo certbot --nginx -d yourdomain.com -d api.yourdomain.com
```

### Step 6: Deploy Frontend (5 minutes)

1. **Update frontend config**:
   ```javascript
   // In frontend/vite.config.js, change frappeProxy to false
   // Add your API URL in define section
   ```

2. **Deploy to Vercel**:
   ```bash
   cd frontend
   npx vercel
   # Follow prompts, add custom domain: app.yourdomain.com
   ```

## ✅ Testing Your Deployment

1. **Backend**: Visit `https://api.yourdomain.com/lms`
2. **Frontend**: Visit `https://app.yourdomain.com`
3. **Login**: Username: `Administrator`, Password: (what you set in script)

## 🆘 If Something Goes Wrong

**Common fixes:**
```bash
# Restart services
sudo supervisorctl restart frappe:*
sudo systemctl restart nginx

# Check logs
sudo tail -f /var/log/nginx/error.log
```

**Get help:**
- Check the full guide: `PRODUCTION_DEPLOYMENT_GUIDE.md`
- Common issues are covered in the troubleshooting section

## 💰 Total Costs (Monthly)
- Domain: ~$1-2
- VPS: $6 (Hostinger) 
- Database: $5 (PlanetScale)
- Frontend: $0 (Vercel free tier)
- **Total: ~$12-13/month**

## 🎯 Success!

If everything worked, you now have:
- ✅ Frontend on Vercel with CDN
- ✅ Backend on VPS with SSL
- ✅ Managed database
- ✅ Production-ready LMS

Time to add content and users! 🎉