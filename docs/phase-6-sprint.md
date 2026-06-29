# Phase 6 Sprint — Material Issue + Production Batch

## Sprint Goal

Build the manufacturing execution handoff after Production Request approval.

The target flow is:

```txt
Approved Production Request
→ Material Issue
→ Deduct Raw Material / Packaging Inventory
→ Generate Stock Movement
→ Create Production Batch / WIP
```

## Scope

### Backend

- Add `MaterialIssue` model.
- Add `MaterialIssueItem` model.
- Add `ProductionBatch` model.
- Add `ProductionBatchMaterial` model.
- Add material issue queue endpoint for approved production requests.
- Add prepare material issue flow.
- Add issue material action.
- Deduct inventory available quantity during issue.
- Generate `material_issue` stock movements.
- Create production batch after successful issue.
- Update production request status to `in_progress`.

### Frontend

- Add `/material-issue` page.
- Add approved production request queue.
- Add prepare issue action.
- Add material issue review table.
- Add issue and cancel actions.
- Add `/production-batches` page.
- Add production batch list and detail expansion.
- Add start and cancel batch actions.

## Validation Checklist

- Approved production requests appear in Material Issue queue.
- Material issue can be prepared from an approved production request.
- Material issue items are allocated from available inventory.
- Issue action deducts inventory quantities.
- Stock movement records are generated with type `material_issue`.
- Production batch is created after successful issue.
- Production request status changes to `in_progress`.
- Production batch can be started.

## Out of Scope

- Finished goods receipt.
- Final QC.
- Finished goods inventory update.
- Costing / COGS.
- Machine schedule / operator tracking.
