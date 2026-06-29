import { NavLink } from 'react-router-dom';

const menuGroups = [
  {
    label: 'Overview',
    items: [{ label: 'Dashboard', path: '/dashboard', icon: 'grid' }],
  },
  {
    label: 'Master Data',
    items: [
      { label: 'Units', path: '/units', icon: 'ruler' },
      { label: 'Item Categories', path: '/item-categories', icon: 'layers' },
      { label: 'Items', path: '/items', icon: 'box' },
      { label: 'Suppliers', path: '/suppliers', icon: 'truck' },
      { label: 'Warehouses', path: '/warehouses', icon: 'warehouse' },
      { label: 'Locations', path: '/locations', icon: 'pin' },
    ],
  },
  {
    label: 'Warehouse',
    items: [
      { label: 'Raw Material Receiving', path: '/receiving', icon: 'download' },
      { label: 'Incoming QC', path: '/qc', icon: 'check' },
      { label: 'Put Away', path: '/put-away', icon: 'archive' },
      { label: 'Inventory', path: '/inventory', icon: 'stack' },
      { label: 'Stock Movement', path: '/stock-movement', icon: 'activity' },
    ],
  },
  {
    label: 'Manufacturing',
    items: [
      { label: 'Recipe / BOM', path: '/recipes', icon: 'recipe' },
      { label: 'Production Requests', path: '/production-requests', icon: 'clipboard' },
      { label: 'Material Issue', path: '/material-issue', icon: 'send' },
      { label: 'Production Batches', path: '/production-batches', icon: 'settings' },
      { label: 'FG Receipt & Final QC', path: '/finished-goods', icon: 'spark' },
    ],
  },
  {
    label: 'Outbound',
    items: [
      { label: 'Delivery Orders', path: '/delivery-orders', icon: 'route' },
    ],
  },
  {
    label: 'System',
    items: [{ label: 'Users', path: '/users', icon: 'users' }],
  },
];

const iconMap = {
  activity: '↔',
  archive: '▣',
  box: '□',
  check: '✓',
  clipboard: '▤',
  download: '↓',
  grid: '▦',
  layers: '▥',
  pin: '⌖',
  recipe: '✧',
  route: '➜',
  ruler: '⌁',
  send: '↗',
  settings: '⚙',
  spark: '✦',
  stack: '▰',
  truck: '▸',
  users: '◉',
  warehouse: '⌂',
};

function Sidebar() {
  return (
    <aside className="sidebar mazer-sidebar">
      <div className="sidebar-brand">
        <div className="brand-mark">FF</div>
        <div>
          <h1>FactoryFlow</h1>
          <span>Manufacturing WMS</span>
        </div>
      </div>

      <div className="sidebar-summary-card">
        <span>Final MVP</span>
        <strong>Coffee Manufacturing Flow</strong>
        <small>Receiving → QC → Production → Delivery</small>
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
                <span className="sidebar-icon" aria-hidden="true">{iconMap[item.icon]}</span>
                <span>{item.label}</span>
              </NavLink>
            ))}
          </div>
        ))}
      </nav>
    </aside>
  );
}

export default Sidebar;
