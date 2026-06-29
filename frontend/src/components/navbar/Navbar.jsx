function Navbar() {
  return (
    <header className="topbar mazer-topbar shadow-sm">
      <div className="topbar-title-block">
        <button type="button" className="topbar-menu-button" aria-label="Open navigation">
          <span />
          <span />
          <span />
        </button>
        <div>
          <p className="topbar-eyebrow">FactoryFlow WMS</p>
          <h2>Manufacturing Warehouse Dashboard</h2>
        </div>
      </div>

      <div className="topbar-actions">
        <div className="topbar-search">
          <span>⌕</span>
          <input type="search" placeholder="Search module, SKU, movement..." aria-label="Search" />
        </div>
        <span className="environment-pill">Portfolio MVP</span>
        <div className="topbar-icon-button" title="Demo mode">✦</div>
        <div className="topbar-user">
          <div className="user-avatar">A</div>
          <div>
            <strong>Admin User</strong>
            <span>Warehouse Manager</span>
          </div>
        </div>
      </div>
    </header>
  );
}

export default Navbar;
