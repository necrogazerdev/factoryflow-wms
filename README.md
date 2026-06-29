# FactoryFlow WMS

FactoryFlow WMS is a manufacturing-lite Warehouse Management System built as a full-stack portfolio project for a ready-to-drink coffee production business.

The project focuses on the operational flow between warehouse and production teams: raw material receiving, incoming QC, put away, inventory, recipe/BOM, production request, material issue, production batch, finished goods receipt, final QC, finished goods inventory, delivery order, and stock movement audit trail.

## Project Status

Final MVP flow is complete.

```txt
Supplier
  ↓
Raw Material Receiving
  ↓
Incoming QC
  ↓
Put Away
  ↓
Raw Material Inventory
  ↓
Recipe / BOM
  ↓
Production Request
  ↓
Material Issue
  ↓
Production Batch
  ↓
Finished Goods Receipt
  ↓
Final QC
  ↓
Finished Goods Inventory
  ↓
Delivery Order
  ↓
Stock Movement Audit Trail
```

## Tech Stack

### Frontend

- React.js
- Vite
- React Router
- Axios
- Bootstrap 5
- Custom CSS dashboard styling

### Backend

- Ruby on Rails API
- PostgreSQL
- Active Record
- Rack CORS
- JSON REST API

### Deployment Target

- Frontend: Netlify
- Backend: Render
- Database: Render PostgreSQL

## Core Modules

### Foundation

- Dummy login
- Admin layout
- Sidebar navigation
- Dashboard shell
- API client setup
- Health check endpoint

### Master Data

- Units
- Item Categories
- Items
- Suppliers
- Warehouses
- Locations

### Warehouse Operations

- Raw Material Receiving
- Incoming QC
- Put Away
- Inventory
- Stock Movement

### Manufacturing-lite Flow

- Recipe / BOM
- Production Request
- Material Issue
- Production Batch
- Finished Goods Receipt
- Final QC

### Outbound Flow

- Finished Goods Inventory
- Delivery Orders
- Reserve Stock
- Ship Order

## Sample Finished Goods Products

- Kopi Susu Gula Aren 250ml
- Kopi Susu Rum 250ml
- Kopi Susu Original 250ml
- Americano 250ml
- Long Black 250ml
- Kopi Susu Hazelnut 250ml
- Americano Orange Syrup 250ml

## Local Setup

### 1. Clone Repository

```bash
git clone https://github.com/necrogazerdev/factoryflow-wms.git
cd factoryflow-wms
```

### 2. Backend Setup

```bash
cd backend
bundle install
cp .env.example .env
rails db:create
rails db:migrate
rails db:seed
rails s -p 3000
```

Backend runs on:

```txt
http://localhost:3000
```

Health check:

```bash
curl http://localhost:3000/healthz
curl http://localhost:3000/api/v1/health
```

### 3. Frontend Setup

Open a new terminal:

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

## Dummy Login

Use any email and password on `/login`.

Recommended dummy credential:

```txt
Email: admin@factoryflow.test
Password: password
```

## Main Demo Flow

Use this flow to demo the project:

1. Open dashboard and review operational summary.
2. Create raw material receiving from supplier.
3. Submit receiving to Incoming QC.
4. Pass, reject, or partial pass received materials.
5. Put away QC-passed materials to warehouse location.
6. Check raw material inventory and stock movement.
7. Create production request from Recipe / BOM.
8. Approve production request if materials are available.
9. Issue material and create production batch.
10. Record finished goods receipt.
11. Run final QC for produced goods.
12. Check finished goods inventory.
13. Create delivery order.
14. Reserve stock.
15. Ship delivery order.
16. Review stock movement audit trail.

## Important API Endpoints

```txt
GET /api/v1/dashboard/summary
GET /api/v1/items
GET /api/v1/receivings
GET /api/v1/quality_checks
GET /api/v1/receiving_items/put_away_queue
GET /api/v1/inventories
GET /api/v1/stock_movements
GET /api/v1/recipes
GET /api/v1/production_requests
GET /api/v1/material_issues
GET /api/v1/production_batches
GET /api/v1/finished_goods_receipts
GET /api/v1/delivery_orders
```

## Project Structure

```txt
factoryflow-wms/
  frontend/
    src/
      app/
      components/
      domains/
      layouts/
      services/
      styles/
  backend/
    app/
      controllers/
      models/
    config/
    db/
  docs/
```

## Documentation

- `docs/demo-flow-checklist.md`
- `docs/deployment-guide.md`
- `docs/final-polish-portfolio.md`
- `docs/super-sprint-final-mvp.md`

## Portfolio Highlight

FactoryFlow WMS demonstrates full-stack capability across:

- Business process analysis
- Relational data modeling
- REST API development
- React dashboard UI development
- Inventory and stock movement logic
- Manufacturing-lite workflow design
- End-to-end operational flow implementation

## UI Template Migration

FactoryFlow WMS now uses a Mazer-inspired dashboard UI layer. The migration focuses on presentation only: layout, sidebar grouping, navbar, stat cards, tables, badges, and responsive polish. No backend APIs, database schema, business logic, or route paths are changed by this UI template migration.

See `docs/ui-template-migration.md` for validation notes.
