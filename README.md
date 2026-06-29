# FactoryFlow WMS

Manufacturing-lite Warehouse Management System for ready-to-drink coffee production.

## Phase 1 Scope

This repository contains the initial project foundation:

- Monorepo structure
- React + Vite frontend skeleton
- Rails API backend skeleton
- Dummy login flow
- Admin dashboard layout
- Sidebar and navbar
- API client setup
- Health check endpoint

## Project Structure

```txt
factoryflow-wms/
  frontend/
  backend/
  docs/
```

## Main Business Flow

```txt
Supplier
  ↓
Raw Material Receiving
  ↓
Incoming QC
  ↓
Put Away to Raw Material Location
  ↓
Raw Material Inventory
  ↓
Production Request
  ↓
Material Issue
  ↓
WIP / Production Batch
  ↓
Finished Goods Receipt
  ↓
Final QC
  ↓
Finished Goods Inventory
  ↓
Outbound / Delivery
```

## Finished Goods Products

- Kopi Susu Gula Aren
- Kopi Susu Rum
- Kopi Susu Original
- Americano
- Long Black
- Kopi Susu Hazelnut
- Americano Orange Syrup

## Local Setup

### Frontend

```bash
cd frontend
npm install
cp .env.example .env
npm run dev
```

Frontend runs on:

```txt
http://localhost:5173
```

### Backend

```bash
cd backend
bundle install
cp .env.example .env
rails db:create
rails s -p 3000
```

Backend runs on:

```txt
http://localhost:3000
```

Health check:

```txt
GET http://localhost:3000/healthz
GET http://localhost:3000/api/v1/health
```

## Dummy Login

Use any email and password on `/login`.

Recommended dummy credential:

```txt
Email: admin@factoryflow.test
Password: password
```
