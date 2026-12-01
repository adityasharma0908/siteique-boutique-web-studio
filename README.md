# SITEIQUE

### Boutique Digital Studio

A modern full-stack digital studio platform built for creative brands and businesses.

Siteique combines a polished React frontend with a secure backend API, PostgreSQL database, JWT authentication, and an admin dashboard for managing project inquiries.

---

## 🌐 Live Project

**Live Website:**  
https://siteique-boutique-web-studio.vercel.app

**Admin Dashboard:**  
https://siteique-boutique-web-studio.vercel.app/admin/login

---

## ✨ Features

### Client Website
- Modern boutique studio landing page
- Responsive design
- Services and studio information
- Project inquiry/contact form
- Smooth animations and interactions
- Mobile-friendly interface

### Inquiry Management
- Client inquiries stored in PostgreSQL
- Inquiry status tracking
- Admin dashboard for managing submissions
- Status workflow:
  - `NEW`
  - `CONTACTED`
  - `IN_PROGRESS`
  - `COMPLETED`

### Authentication
- Admin login system
- Password hashing using bcrypt
- JWT-based authentication
- Protected admin API routes
- Protected admin dashboard

---

## 🏗️ Architecture

```text
                SITEIQUE
                   │
        ┌──────────┴──────────┐
        │                     │
     Frontend              Backend
        │                     │
 React + TypeScript      Node.js + Express
        │                     │
        │                  REST API
        │                     │
        │                  Prisma ORM
        │                     │
        └──────────────┬──────┘
                       │
                  PostgreSQL
                    Supabase
                       │
                Protected Admin
                   Dashboard
```

---

## 🛠️ Tech Stack

### Existing hosted deployment

The original hosted setup remains documented below. The Docker/EC2 setup above
is the reproducible deployment path used by the CI/CD workflow.

#### Frontend
- React
- TypeScript
- Vite
- Custom CSS / Design System
- GSAP
- React Router

#### Backend
- Node.js
- Express.js
- TypeScript
- Prisma ORM
- PostgreSQL
- bcryptjs
- JSON Web Tokens (JWT)
- CORS
- dotenv

### Deployment
- Vercel — Frontend
- Render — Backend
- Supabase — PostgreSQL Database

---

## 📁 Project Structure

```text
siteique-boutique-web-studio/
│
├── frontend/
│   ├── public/
│   ├── src/
│   │   ├── components/
│   │   ├── pages/
│   │   └── ...
│   ├── package.json
│   ├── vite.config.ts
│   └── vercel.json
│
├── backend/
│   ├── src/
│   │   ├── controllers/
│   │   ├── lib/
│   │   ├── middleware/
│   │   ├── routes/
│   │   └── server.ts
│   │
│   ├── prisma/
│   │   └── schema.prisma
│   │
│   ├── package.json
│   └── tsconfig.json
│
├── .gitignore
└── README.md
```

---

## 🔐 Authentication Flow

The admin authentication system follows this flow:

```text
Admin Login
     │
     ▼
POST /api/auth/login
     │
     ▼
Verify credentials
     │
     ▼
bcrypt password comparison
     │
     ▼
JWT token generated
     │
     ▼
Token stored by frontend
     │
     ▼
Protected API requests
     │
     ▼
Admin Dashboard
```

Protected inquiry endpoints require a valid JWT Bearer token.

---

## 🔌 API Endpoints

### Authentication

#### Login

```http
POST /api/auth/login
```

Used by the admin dashboard to authenticate an administrator.

### Inquiries

#### Create Inquiry

```http
POST /api/inquiries
```

Public endpoint used by the website contact form.

#### Get Inquiries

```http
GET /api/inquiries
Authorization: Bearer <token>
```

Returns submitted inquiries for authenticated administrators.

#### Update Inquiry

```http
PATCH /api/inquiries/:id
Authorization: Bearer <token>
```

Updates the status of an inquiry.

---

## 🗄️ Database

Siteique uses **PostgreSQL** with **Prisma ORM**.

### User

Stores administrator authentication information.

```text
User
├── id
├── email
├── password
└── createdAt
```

### Inquiry

Stores project inquiries submitted through the website.

```text
Inquiry
├── id
├── name
├── email
├── company
├── projectType
├── budget
├── message
├── status
└── createdAt
```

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

---

## 🚀 Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/adityasharma0908/siteique-boutique-web-studio.git
cd siteique-boutique-web-studio
```

### 2. Run the Frontend

```bash
cd frontend
npm install
npm run dev
```

The frontend will run locally using Vite.

### 3. Run the Backend

Open another terminal:

```bash
cd backend
npm install
npm run dev
```

The backend API runs on the configured server port.

---

## 🔑 Environment Variables

### Frontend

Create:

```text
frontend/.env
```

Add:

```env
VITE_API_URL=http://localhost:5000
```

### Backend

Create:

```text
backend/.env
```

Add:

```env
DATABASE_URL=your_postgresql_connection_string
JWT_SECRET=your_jwt_secret
```

Never commit environment files or secret values to GitHub.

---

## 📦 Production Deployment

### Docker Compose / AWS EC2

The repository now includes a production-ready Docker path:

```bash
cp .env.example .env
# Set strong database, JWT, and production domain values in .env
docker compose up -d --build
```

The stack contains separate frontend and backend images plus PostgreSQL. The
frontend is built with `VITE_API_URL=/api`, and the backend exposes a
`/health` endpoint for container checks. For EC2, use the scripts in
`deploy/ec2/` to install Docker, Nginx, UFW, and SSH hardening. Nginx routes
the public HTTPS traffic to the frontend and `/api` traffic to the backend.

Pushes to `main` run `.github/workflows/ci-cd.yml`, which tests both apps,
publishes images to GitHub Container Registry, and deploys the commit SHA when
the EC2 secrets are configured.

### Frontend

The React frontend is deployed using **Vercel**.

Vercel is configured with:

```text
Root Directory: frontend
Build Command: npm run build
Output Directory: dist
```

### Backend

The Express API is deployed using **Render**.

#### Database

The production PostgreSQL database is hosted using **Supabase**.

---

## 🎯 Project Highlights

This project demonstrates experience with:

- Full-stack web application development
- React and TypeScript
- REST API development
- Database design
- Prisma ORM
- PostgreSQL
- Authentication and authorization
- JWT
- Password hashing
- Protected API routes
- Admin dashboard development
- Frontend/backend integration
- Cloud deployment
- Git and GitHub
- Responsive UI development

---

## 🔮 Future Improvements

Potential future improvements include:

- HTTP-only cookie-based authentication
- Role-based access control
- Inquiry deletion and bulk management
- Dashboard analytics
- Email notifications for new inquiries
- Image/content management
- Automated testing
- Rate limiting and stricter API security

---

## 👨‍💻 Developer

**Aditya Sharma**

Computer Science Engineering Student

1000019452@dit.edu.in
adityaksharma0908@gmail.com

DIT University, Dehradun
