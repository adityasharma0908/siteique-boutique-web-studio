# Siteique EC2 deployment

## 1. Provision the VM

Use an Ubuntu LTS EC2 instance with a security group that allows:

- SSH (`22`) only from your administration IP
- HTTP (`80`) from the internet
- HTTPS (`443`) from the internet

Do not expose ports `5000`, `5432`, or `8080` publicly.

Run `deploy/ec2/bootstrap.sh` once as root. Set `ADMIN_CIDR` and
`SSH_PUBLIC_KEY` first. The script installs Docker, Nginx, UFW, Fail2ban,
creates the deployment user, and disables password-based SSH.

## 2. Configure the application

Copy `docker-compose.prod.yml` and a production `.env` file to
`/opt/siteique`. Start from the root `.env.example` and set strong values for
the database password and JWT secret. Set `CORS_ORIGIN` to the HTTPS domain.

The production Compose file keeps PostgreSQL on the private Docker network and
binds the application ports to localhost only.

## 3. Configure the registry

If the GHCR packages are private, run `deploy/ec2/install-ghcr.sh` on the VM
with a GitHub token that has `read:packages` access. Never commit that token.

## 4. Configure Nginx and HTTPS

Replace `siteique.example.com` in `deploy/ec2/siteique.nginx.conf`, copy it to
`/etc/nginx/sites-available/siteique`, enable it, and reload Nginx:

```bash
sudo mkdir -p /var/www/certbot
sudo ln -s /etc/nginx/sites-available/siteique /etc/nginx/sites-enabled/siteique
sudo nginx -t && sudo systemctl reload nginx
```

Point the domain's DNS A record to the EC2 public IP, then issue the certificate:

```bash
sudo certbot --nginx -d siteique.example.com
```

## 5. Configure GitHub Actions

Add these repository secrets:

- `EC2_HOST`
- `EC2_USER`
- `EC2_SSH_KEY`

After that, every push to `main` runs tests, publishes both images to GHCR,
and deploys the commit SHA to the VM.
