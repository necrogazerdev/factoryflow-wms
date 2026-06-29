import { Outlet } from 'react-router-dom';
import Sidebar from '../components/sidebar/Sidebar.jsx';
import Navbar from '../components/navbar/Navbar.jsx';

function AdminLayout() {
  return (
    <div className="admin-shell">
      <Sidebar />
      <div className="admin-main">
        <Navbar />
        <main className="admin-content">
          <Outlet />
        </main>
      </div>
    </div>
  );
}

export default AdminLayout;
