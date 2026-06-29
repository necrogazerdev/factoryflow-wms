# UI Template Migration Sprint

## Summary

This sprint applies a Mazer-inspired dashboard visual system to FactoryFlow WMS without changing backend logic, API contracts, routes, or business flows.

## Scope

- Modern dashboard shell inspired by Bootstrap admin templates.
- Refined sidebar with grouped navigation and lightweight icons.
- Polished topbar with search affordance, portfolio badge, and user block.
- Improved stat cards, table hover states, status badges, and dashboard hero.
- Better responsive behavior for tablet and mobile widths.

## Non-goals

This sprint intentionally does not change:

- Rails API behavior
- Database schema
- Inventory logic
- QC transitions
- Production flow
- Delivery flow
- Route paths
- Existing service calls

## Validation Checklist

- `/dashboard` loads with real summary data.
- Sidebar links still navigate to the same pages.
- API connection status still displays on dashboard.
- Recent stock movements still render correctly.
- All operational pages remain accessible:
  - `/receiving`
  - `/qc`
  - `/put-away`
  - `/inventory`
  - `/recipes`
  - `/production-requests`
  - `/material-issue`
  - `/production-batches`
  - `/finished-goods`
  - `/delivery-orders`
  - `/stock-movement`
- `npm run build` succeeds.
