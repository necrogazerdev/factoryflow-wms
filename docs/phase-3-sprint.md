# Phase 3 Sprint — Raw Material Receiving + Incoming QC

## Sprint Goal

Build the first operational flow for FactoryFlow WMS: receiving raw materials or packaging materials from suppliers, submitting them to incoming QC, and recording QC pass/reject/partial-pass results.

## Scope

### Backend

- Add `receivings` table.
- Add `receiving_items` table.
- Add `quality_checks` table.
- Add Receiving, ReceivingItem, and QualityCheck models.
- Add API endpoints for receiving CRUD.
- Add API endpoint to submit receiving to QC.
- Add API endpoint to record incoming QC result per receiving item.
- Add seed examples for draft and QC pending receiving data.

### Frontend

- Add Receiving list page.
- Add New Receiving form.
- Add Receiving detail page.
- Add Incoming QC queue page.
- Add quick pass/reject buttons and partial QC quantity input.
- Add receiving and QC status badges.

## Business Flow

```txt
Supplier
→ Raw Material Receiving
→ QC Pending
→ Incoming QC
→ Pass / Reject / Partial Pass
```

## Status Lifecycle

### Receiving Status

```txt
draft
received
qc_pending
qc_completed
partially_accepted
rejected
completed
cancelled
```

### Receiving Item QC Status

```txt
pending
passed
partial_passed
rejected
```

## Test Checklist

### Backend

```bash
cd backend
rails db:migrate
rails db:seed
rails s -p 3000
```

In another terminal:

```bash
curl http://localhost:3000/api/v1/receivings
curl http://localhost:3000/api/v1/quality_checks
```

### Frontend

```bash
cd frontend
npm run dev
```

Open:

```txt
http://localhost:5173/receiving
http://localhost:5173/receiving/new
http://localhost:5173/qc
```

## Acceptance Criteria

- User can create a receiving record from a supplier.
- User can add raw material or packaging material items.
- Receiving can be submitted to Incoming QC.
- QC staff can mark items as pass, reject, or partial pass.
- Receiving status changes based on QC result.
- QC records are stored in `quality_checks`.
