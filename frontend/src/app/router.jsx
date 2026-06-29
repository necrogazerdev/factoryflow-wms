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
        path: 'production',
        element: <PlaceholderPage title="Production" />,
      },
      {
        path: 'inventory',
        element: <PlaceholderPage title="Inventory" />,
      },
      {
        path: 'stock-movement',
        element: <PlaceholderPage title="Stock Movement" />,
      },
      {
        path: 'delivery-orders',
        element: <PlaceholderPage title="Delivery Orders" />,
      },
      {
        path: 'users',
        element: <PlaceholderPage title="Users & Roles" />,
      },
    ],
  },
]);

export default router;
