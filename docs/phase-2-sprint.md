# Phase 2 Sprint — Master Data Foundation

## Sprint Goal
Build the first real data foundation for FactoryFlow WMS so later phases can reuse master records for receiving, QC, inventory, production, and delivery.

## Scope
- Units
- Item Categories
- Items
- Suppliers
- Warehouses
- Locations

## Backend Deliverables
- Database migrations for master data entities
- Active Record models and validations
- REST API controllers under `/api/v1`
- Search and status filters on index endpoints
- Idempotent seed data for bottled coffee manufacturing domain

## Frontend Deliverables
- Sidebar master data grouping
- CRUD list/form pages for all master data entities
- Search, status filter, and resource-specific filters
- API service abstraction for master data
- Responsive table and form styling

## API Endpoints
```txt
GET    /api/v1/units
POST   /api/v1/units
GET    /api/v1/units/:id
PUT    /api/v1/units/:id
DELETE /api/v1/units/:id

GET    /api/v1/item_categories
POST   /api/v1/item_categories
GET    /api/v1/item_categories/:id
PUT    /api/v1/item_categories/:id
DELETE /api/v1/item_categories/:id

GET    /api/v1/suppliers
POST   /api/v1/suppliers
GET    /api/v1/suppliers/:id
PUT    /api/v1/suppliers/:id
DELETE /api/v1/suppliers/:id

GET    /api/v1/warehouses
POST   /api/v1/warehouses
GET    /api/v1/warehouses/:id
PUT    /api/v1/warehouses/:id
DELETE /api/v1/warehouses/:id

GET    /api/v1/locations
POST   /api/v1/locations
GET    /api/v1/locations/:id
PUT    /api/v1/locations/:id
DELETE /api/v1/locations/:id

GET    /api/v1/items
POST   /api/v1/items
GET    /api/v1/items/:id
PUT    /api/v1/items/:id
DELETE /api/v1/items/:id
```

## Manual Test Checklist
- Run backend migration and seeds successfully.
- Check `/api/v1/units` returns seeded units.
- Check `/api/v1/items` returns coffee raw materials, packaging materials, and finished goods.
- Open frontend `/units`, `/item-categories`, `/items`, `/suppliers`, `/warehouses`, `/locations`.
- Create a new record from each page.
- Edit a record from each page.
- Search by name/code.
- Filter by status.
- Delete a test record that has no dependency.

## Notes
- This sprint intentionally does not create inventory quantities yet.
- `items` is intentionally shared for raw materials, packaging materials, semi-finished goods, and finished goods using `item_type`.
- `locations` are scoped under `warehouses` and have unique codes per warehouse.
