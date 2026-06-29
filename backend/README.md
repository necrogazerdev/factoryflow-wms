# FactoryFlow WMS Backend

Rails API backend for FactoryFlow WMS.

## Setup

```bash
bundle install
cp .env.example .env
rails db:create
rails s -p 3000
```

## Health Endpoints

```txt
GET /healthz
GET /api/v1/health
```

## Environment

```txt
DATABASE_HOST=localhost
DATABASE_USERNAME=postgres
DATABASE_PASSWORD=
DATABASE_PORT=5432
FRONTEND_ORIGIN=http://localhost:5173
```

## Notes

This is a Phase 1 API foundation. Business models for inventory, receiving, QC,
production, and delivery will be added in later phases.
