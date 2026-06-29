import { NavLink } from 'react-router-dom';

const menuGroups = [
  {
    label: 'Overview',
    items: [{ label: 'Dashboard', path: '/dashboard' }],
  },
  {
    label: 'Master Data',
    items: [
      { label: 'Units', path: '/units' },
      { label: 'Item Categories', path: '/item-categories' },
      { label: 'Items', path: '/items' },
      { label: 'Suppliers', path: '/suppliers' },
      { label: 'Warehouses', path: '/warehouses' },
      { label: 'Locations', path: '/locations' },
    ],
  },
  {
    label: 'Warehouse',
    items: [
      { label: 'Raw Material Receiving', path: '/receiving' },
      { label: 'Incoming QC', path: '/qc' },
      { label: 'Put Away', path: '/put-away' },
      { label: 'Inventory', path: '/inventory' },
      { label: 'Stock Movement', path: '/stock-movement' },
    ],
  },
  {
    label: 'Manufacturing',
    items: [
      { label: 'Recipe / BOM', path: '/recipes' },
      { label: 'Production Requests', path: '/production-requests' },
      { label: 'Material Issue', path: '/material-issue' },
      { label: 'Production Batches', path: '/production-batches' },
      { label: 'FG Receipt & Final QC', path: '/finished-goods' },
    ],
  },
  {
    label: 'Outbound',
    items: [
      { label: 'Delivery Orders', path: '/delivery-orders' },
    ],
  },
  {
    label: 'System',
    items: [{ label: 'Users', path: '/users' }],
  },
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

      <nav className="sidebar-menu" aria-label="Main navigation">
        {menuGroups.map((group) => (
          <div className="sidebar-group" key={group.label}>
            <span className="sidebar-group-label">{group.label}</span>
            {group.items.map((item) => (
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
          </div>
        ))}
      </nav>
    </aside>
  );
}

export default Sidebar;
