import { createBrowserRouter, Navigate } from 'react-router-dom';
import AuthLayout from '../layouts/AuthLayout.jsx';
import AdminLayout from '../layouts/AdminLayout.jsx';
import LoginPage from '../domains/auth/LoginPage.jsx';
import DashboardPage from '../domains/dashboard/DashboardPage.jsx';
import PlaceholderPage from '../components/placeholders/PlaceholderPage.jsx';
import UnitsPage from '../domains/master-data/UnitsPage.jsx';
import ItemCategoriesPage from '../domains/master-data/ItemCategoriesPage.jsx';
import ItemsPage from '../domains/master-data/ItemsPage.jsx';
import SuppliersPage from '../domains/master-data/SuppliersPage.jsx';
import WarehousesPage from '../domains/master-data/WarehousesPage.jsx';
import LocationsPage from '../domains/master-data/LocationsPage.jsx';
import ReceivingListPage from '../domains/receiving/ReceivingListPage.jsx';
import ReceivingFormPage from '../domains/receiving/ReceivingFormPage.jsx';
import ReceivingDetailPage from '../domains/receiving/ReceivingDetailPage.jsx';
import IncomingQcPage from '../domains/qc/IncomingQcPage.jsx';
import PutAwayPage from '../domains/put-away/PutAwayPage.jsx';
import InventoryListPage from '../domains/inventory/InventoryListPage.jsx';
import StockMovementPage from '../domains/stock-movement/StockMovementPage.jsx';
import RecipesPage from '../domains/manufacturing/RecipesPage.jsx';
import ProductionRequestsPage from '../domains/manufacturing/ProductionRequestsPage.jsx';
import MaterialIssuePage from '../domains/material-issue/MaterialIssuePage.jsx';
import ProductionBatchesPage from '../domains/production-batch/ProductionBatchesPage.jsx';
import FinishedGoodsReceiptPage from '../domains/finished-goods/FinishedGoodsReceiptPage.jsx';
import DeliveryOrdersPage from '../domains/delivery/DeliveryOrdersPage.jsx';

const router = createBrowserRouter([
  {
    path: '/',
    element: <Navigate to="/dashboard" replace />,
  },
  {
    path: '/',
    element: <AuthLayout />,
    children: [
      {
        path: 'login',
        element: <LoginPage />,
      },
    ],
  },
  {
    path: '/',
    element: <AdminLayout />,
    children: [
      {
        path: 'dashboard',
        element: <DashboardPage />,
      },
      {
        path: 'units',
        element: <UnitsPage />,
      },
      {
        path: 'item-categories',
        element: <ItemCategoriesPage />,
      },
      {
        path: 'items',
        element: <ItemsPage />,
      },
      {
        path: 'master-items',
        element: <Navigate to="/items" replace />,
      },
      {
        path: 'suppliers',
        element: <SuppliersPage />,
      },
      {
        path: 'warehouses',
        element: <WarehousesPage />,
      },
      {
        path: 'locations',
        element: <LocationsPage />,
      },
      {
        path: 'warehouse-locations',
        element: <Navigate to="/locations" replace />,
      },
      {
        path: 'receiving',
        element: <ReceivingListPage />,
      },
      {
        path: 'receiving/new',
        element: <ReceivingFormPage />,
      },
      {
        path: 'receiving/:id',
        element: <ReceivingDetailPage />,
      },
      {
        path: 'qc',
        element: <IncomingQcPage />,
      },
      {
        path: 'put-away',
        element: <PutAwayPage />,
      },
      {
        path: 'recipes',
        element: <RecipesPage />,
      },
      {
        path: 'production-requests',
        element: <ProductionRequestsPage />,
      },
      {
        path: 'production',
        element: <ProductionRequestsPage />,
      },
      {
        path: 'material-issue',
        element: <MaterialIssuePage />,
      },
      {
        path: 'production-batches',
        element: <ProductionBatchesPage />,
      },
      {
        path: 'finished-goods',
        element: <FinishedGoodsReceiptPage />,
      },
      {
        path: 'inventory',
        element: <InventoryListPage />,
      },
      {
        path: 'stock-movement',
        element: <StockMovementPage />,
      },
      {
        path: 'stock-movements',
        element: <StockMovementPage />,
      },
      {
        path: 'delivery-orders',
        element: <DeliveryOrdersPage />,
      },
      {
        path: 'users',
        element: <PlaceholderPage title="Users & Roles" />,
      },
    ],
  },
]);

export default router;
