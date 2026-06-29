import { NavLink } from 'react-router-dom';

const menuItems = [
  { label: 'Dashboard', path: '/dashboard' },
  { label: 'Master Items', path: '/master-items' },
  { label: 'Suppliers', path: '/suppliers' },
  { label: 'Warehouse Locations', path: '/warehouse-locations' },
  { label: 'Receiving', path: '/receiving' },
  { label: 'QC', path: '/qc' },
  { label: 'Production', path: '/production' },
  { label: 'Inventory', path: '/inventory' },
  { label: 'Stock Movement', path: '/stock-movement' },
  { label: 'Delivery Orders', path: '/delivery-orders' },
  { label: 'Users', path: '/users' },
];

function Sidebar() {
  return (
    <aside className="sidebar">
      <div className="sidebar-brand">
        <div className="brand-mark">FF</div>
        <div>
          <h1>FactoryFlow</h1>
          <span>Manufacturing WMS</span>
        </div>
      </div>

      <nav className="sidebar-menu">
        {menuItems.map((item) => (
          <NavLink
            key={item.path}
            to={item.path}
            className={({ isActive }) =>
              isActive ? 'sidebar-link active' : 'sidebar-link'
            }
          >
            {item.label}
          </NavLink>
        ))}
      </nav>
    </aside>
  );
}

export default Sidebar;
