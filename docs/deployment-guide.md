# Deployment Guide - FactoryFlow WMS

This guide prepares FactoryFlow WMS for portfolio deployment.

## Target Deployment

- Frontend: Netlify
- Backend: Render Web Service
- Database: Render PostgreSQL

## Backend Deployment - Render

### 1. Create PostgreSQL Database

In Render:

1. Create a new PostgreSQL database.
2. Copy the internal database URL.
3. Use it as the Rails `DATABASE_URL` environment variable.

### 2. Create Web Service

Connect the GitHub repository and set the root directory to:

```txt
backend
```

### 3. Build Command

```bash
bundle install
```

### 4. Start Command

```bash
bundle exec rails server -p $PORT -e production
```

### 5. Environment Variables

```txt
RAILS_ENV=production
RAILS_LOG_TO_STDOUT=true
RAILS_SERVE_STATIC_FILES=true
DATABASE_URL=<render-postgres-database-url>
FRONTEND_ORIGIN=<netlify-frontend-url>
```

### 6. Migration and Seed

Run from Render shell or one-off job:

```bash
bundle exec rails db:migrate
bundle exec rails db:seed
```

## Frontend Deployment - Netlify

### 1. Create Netlify Site

Connect the GitHub repository and set the base directory to:

```txt
frontend
```

### 2. Build Command

```bash
npm run build
```

### 3. Publish Directory

```txt
frontend/dist
```

If Netlify base directory is already set to `frontend`, use:

```txt
dist
```

### 4. Environment Variables

```txt
VITE_API_BASE=<render-backend-url>
```

Example:

```txt
VITE_API_BASE=https://factoryflow-wms-api.onrender.com
```

## CORS Check

Make sure backend CORS allows the Netlify frontend URL.

Recommended env usage:

```txt
FRONTEND_ORIGIN=https://your-netlify-site.netlify.app
```

## Local Production Build Test

Before deployment, test frontend build locally:

```bash
cd frontend
npm install
npm run build
```

For backend:

```bash
cd backend
bundle install
rails db:migrate
rails db:seed
rails s -p 3000
```

## Deployment Validation

After deploy, test:

```txt
GET /healthz
GET /api/v1/health
GET /api/v1/dashboard/summary
```

Then open the frontend URL and verify:

- Login page works.
- Dashboard loads.
- Sidebar navigation works.
- API health is connected.
- Main pages load data.

## Notes

For a portfolio project, local Active Storage is enough for now because this MVP does not depend on production file uploads.
