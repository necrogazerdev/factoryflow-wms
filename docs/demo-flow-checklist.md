# FactoryFlow WMS Demo Flow Checklist

Use this checklist when recording a demo video or preparing a portfolio walkthrough.

## Pre-demo Setup

```bash
cd backend
rails db:reset
rails s -p 3000
```

Open a new terminal:

```bash
cd frontend
npm run dev
```

Open:

```txt
http://localhost:5173/login
```

## Demo Flow

### 1. Login

- Open `/login`.
- Input any email and password.
- Click login.
- Confirm redirect to `/dashboard`.

### 2. Dashboard

- Review API health status.
- Review raw material stock.
- Review finished goods stock.
- Review pending QC.
- Review pending delivery.
- Review recent stock movement table.

### 3. Master Data

Open these pages quickly to show foundation data:

- Units
- Item Categories
- Items
- Suppliers
- Warehouses
- Locations

### 4. Raw Material Receiving

- Open Receiving.
- Create receiving from supplier.
- Add raw material / packaging items.
- Submit receiving to QC.

### 5. Incoming QC

- Open Incoming QC.
- Pass item.
- Reject item.
- Partial pass item if needed.
- Confirm accepted quantity and rejected quantity.

### 6. Put Away

- Open Put Away.
- Select QC-passed item.
- Select destination warehouse location.
- Put away accepted quantity.
- Confirm item moves into inventory.

### 7. Inventory and Stock Movement

- Open Inventory.
- Check raw material stock.
- Open Stock Movement.
- Confirm receiving, put away, and other movement records exist.

### 8. Recipe / BOM

- Open Recipe / BOM.
- Show coffee product recipe.
- Show materials required per bottle.

### 9. Production Request

- Open Production Requests.
- Create production request from recipe.
- Check material requirement calculation.
- Check availability and shortage state.
- Approve if ready.

### 10. Material Issue

- Open Material Issue.
- Prepare issue from approved request.
- Issue materials.
- Confirm inventory deduction.
- Confirm stock movement is created.

### 11. Production Batch

- Open Production Batches.
- Start batch if available.
- Confirm production batch exists as WIP record.

### 12. Finished Goods Receipt and Final QC

- Open Finished Goods.
- Create receipt from production batch.
- Record actual output.
- Run final QC.
- Pass or partial pass finished goods.
- Confirm finished goods inventory increases.

### 13. Delivery Orders

- Open Delivery Orders.
- Create delivery order.
- Reserve stock.
- Ship delivery order.
- Confirm stock movement is created.

## Closing Demo Message

FactoryFlow WMS now supports a complete manufacturing-lite warehouse flow from supplier receiving to finished goods delivery, with audit-ready stock movement tracking.
