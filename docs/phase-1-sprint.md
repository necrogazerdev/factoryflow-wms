# Phase 1 Sprint Plan — Project Foundation

## Sprint Goal

Build the initial project foundation for FactoryFlow WMS.

## Scope

- Monorepo setup
- Frontend React + Vite skeleton
- Backend Rails API skeleton
- Dummy authentication UI
- Dashboard layout
- Sidebar and navbar
- API client and health check integration

## Sprint Backlog

| ID | Task | Area | Status |
|---|---|---|---|
| FF-001 | Create monorepo structure | Project | Ready |
| FF-002 | Initialize frontend with React + Vite | Frontend | Ready |
| FF-003 | Install frontend dependencies | Frontend | Ready |
| FF-004 | Create app routing | Frontend | Ready |
| FF-005 | Create AdminLayout and AuthLayout | Frontend | Ready |
| FF-006 | Create dummy login page | Frontend | Ready |
| FF-007 | Create dummy dashboard page | Frontend | Ready |
| FF-008 | Create API client | Frontend | Ready |
| FF-009 | Initialize Rails API backend | Backend | Ready |
| FF-010 | Configure CORS | Backend | Ready |
| FF-011 | Create health endpoints | Backend | Ready |
| FF-012 | Add README and setup guide | Docs | Ready |

## Acceptance Criteria

- User can open `/login`.
- User can submit dummy login and be redirected to `/dashboard`.
- Dashboard page displays sidebar, navbar, and stat cards.
- Frontend API client points to backend base URL from environment config.
- Backend exposes `/healthz` and `/api/v1/health`.
- Frontend can call backend health endpoint from dashboard.
- Project can be run locally using separate frontend and backend commands.
