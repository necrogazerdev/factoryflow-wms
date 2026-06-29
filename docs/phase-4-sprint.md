# Phase 4 Sprint — Put Away + Raw Material Inventory + Stock Movement

## Sprint Goal

Move incoming-QC-passed items into warehouse locations, generate available raw material inventory, and record every stock mutation as a stock movement audit trail.

## Business Flow

```txt
Incoming QC Passed Item
→ Put Away to Raw Material Location
→ Create / Update Inventory
→ Generate Stock Movement
→ Raw Material Available Stock
```

## Backend Scope

- Add `Inventory` model and table.
- Add `StockMovement` model and table.
- Add put away fields to `ReceivingItem`:
  - `put_away_quantity`
  - `put_away_status`
  - `put_away_completed_at`
- Add put away action for receiving items.
- Add put away queue endpoint.
- Add inventory list endpoint.
- Add stock movement list endpoint.
- Generate `put_away` stock movement when put away is completed.

## Frontend Scope

- Add `/put-away` page.
- Add `/inventory` page.
- Add `/stock-movement` page.
- Add destination location selection for put away.
- Add available stock table.
- Add movement audit trail table.

## Acceptance Criteria

- User can see QC-passed receiving items in Put Away Queue.
- User can select a destination location and put away quantity.
- System prevents put away quantity greater than remaining accepted quantity.
- Successful put away creates or updates an inventory record.
- Successful put away creates a stock movement record.
- Inventory page displays stock by item, lot, expiry date, and location.
- Stock Movement page displays audit trail for put away movement.
