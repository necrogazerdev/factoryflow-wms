function Navbar() {
  return (
    <header className="topbar shadow-sm">
      <div>
        <p className="topbar-eyebrow">FactoryFlow WMS</p>
        <h2>Manufacturing Warehouse Dashboard</h2>
      </div>
      <div className="topbar-actions">
        <span className="environment-pill">Portfolio MVP</span>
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
