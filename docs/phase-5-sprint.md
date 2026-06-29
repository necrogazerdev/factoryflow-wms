# Phase 5 Sprint — Recipe / BOM + Production Request

## Sprint Goal

Build the manufacturing-lite foundation after raw material inventory is available.

This phase introduces Recipe / Bill of Material and Production Request so FactoryFlow WMS can calculate material requirements before production starts.

## Scope

### Backend

- Add `recipes` table.
- Add `recipe_materials` table.
- Add `production_requests` table.
- Add `production_request_materials` table.
- Add Recipe CRUD API.
- Add Production Request CRUD API.
- Add material requirement calculation.
- Add available stock check from inventories.
- Add shortage detection.
- Add approve/cancel/recalculate actions.
- Add sample recipes and production requests to seed data.

### Frontend

- Add Recipe / BOM page.
- Add Production Request page.
- Add recipe material builder.
- Add production request creation form.
- Add material requirement preview.
- Add material availability detail.
- Add status badges and approve/recalculate/cancel actions.

## Business Flow

```txt
Finished Good Product
→ Recipe / BOM
→ Production Request
→ Material Requirement Calculation
→ Stock Availability Check
→ Ready / Waiting Material
→ Approval
```

## Acceptance Criteria

- User can create and edit Recipe / BOM.
- User can add multiple materials into one recipe.
- User can create a Production Request from a recipe.
- System calculates required material quantity from target quantity.
- System compares required quantity with available inventory.
- System marks request as `ready` when all materials are available.
- System marks request as `waiting_material` when at least one material is short.
- User can approve only ready production requests.
- User can recalculate material availability.

## Out of Scope

- Material issue stock deduction.
- Production batch execution.
- Finished goods receipt.
- Final QC.
- Finished goods inventory update.

These will be handled in the next phases.
