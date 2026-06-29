import { createBrowserRouter, Navigate } from 'react-router-dom';
import AuthLayout from '../layouts/AuthLayout.jsx';
import AdminLayout from '../layouts/AdminLayout.jsx';
import LoginPage from '../domains/auth/LoginPage.jsx';
import DashboardPage from '../domains/dashboard/DashboardPage.jsx';
import PlaceholderPage from '../components/placeholders/PlaceholderPage.jsx';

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
        path: 'master-items',
        element: <PlaceholderPage title="Master Items" />,
      },
      {
        path: 'suppliers',
        element: <PlaceholderPage title="Suppliers" />,
      },
      {
        path: 'warehouse-locations',
        element: <PlaceholderPage title="Warehouse Locations" />,
      },
      {
        path: 'receiving',
        element: <PlaceholderPage title="Raw Material Receiving" />,
      },
      {
        path: 'qc',
        element: <PlaceholderPage title="Quality Control" />,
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
