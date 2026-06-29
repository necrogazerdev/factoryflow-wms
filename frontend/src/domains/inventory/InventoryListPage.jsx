import { useCallback, useEffect, useState } from 'react';
import inventoryApi from '../../services/inventoryApi.js';
import { formatDecimal, formatLabel, INVENTORY_TYPE_OPTIONS } from './inventoryConstants.js';

function InventoryListPage() {
  const [inventories, setInventories] = useState([]);
  const [search, setSearch] = useState('');
  const [inventoryType, setInventoryType] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const fetchInventories = useCallback(async () => {
    setLoading(true);
    setError('');

    try {
      const data = await inventoryApi.inventories({
        q: search || undefined,
        inventory_type: inventoryType || undefined,
      });
      setInventories(data);
    } catch (fetchError) {
      setError(fetchError.response?.data?.error || 'Failed to load inventory data.');
    } finally {
      setLoading(false);
    }
  }, [search, inventoryType]);

  useEffect(() => {
    fetchInventories();
  }, [fetchInventories]);

  return (
    <section className="page-section operation-page">
      <div className="page-heading master-data-heading">
        <div>
          <p>Inventory</p>
          <h1>Raw Material Inventory</h1>
          <span>View available stock by item, location, lot number, and expiry date after put away.</span>
        </div>
      </div>

      <div className="content-card shadow-sm master-data-list">
        <div className="master-data-toolbar">
          <div>
            <strong>{inventories.length} inventory records</strong>
            <span>Inventory is generated automatically from completed put away actions.</span>
          </div>
          <div className="master-data-filters">
            <input
              type="search"
              className="form-control"
              placeholder="Search SKU, item, lot, location..."
              value={search}
              onChange={(event) => setSearch(event.target.value)}
            />
            <select className="form-select" value={inventoryType} onChange={(event) => setInventoryType(event.target.value)}>
              <option value="">All Types</option>
              {INVENTORY_TYPE_OPTIONS.map((option) => (
                <option key={option.value} value={option.value}>{option.label}</option>
              ))}
            </select>
            <button type="button" className="btn btn-outline-secondary" onClick={fetchInventories}>Refresh</button>
          </div>
        </div>

        {error && <div className="alert alert-danger m-3">{error}</div>}

        <div className="table-responsive">
          <table className="table master-data-table align-middle">
            <thead>
              <tr>
                <th>Item</th>
                <th>Type</th>
                <th>Location</th>
                <th>Lot</th>
                <th>Expiry</th>
                <th>Available</th>
                <th>Reserved</th>
                <th>Damaged</th>
                <th>Status</th>
              </tr>
            </thead>
            <tbody>
              {loading ? (
                <tr><td colSpan="9">Loading inventory...</td></tr>
              ) : inventories.length === 0 ? (
                <tr><td colSpan="9">No inventory records found.</td></tr>
              ) : (
                inventories.map((inventory) => (
                  <tr key={inventory.id}>
                    <td>
                      <strong>{inventory.item?.sku}</strong>
                      <span>{inventory.item?.name}</span>
                    </td>
                    <td>{formatLabel(inventory.inventory_type)}</td>
                    <td>
                      <strong>{inventory.location?.full_code}</strong>
                      <span>{inventory.location?.name}</span>
                    </td>
                    <td>{inventory.lot_number || '-'}</td>
                    <td>{inventory.expiry_date || '-'}</td>
                    <td><strong>{formatDecimal(inventory.available_quantity)} {inventory.item?.unit?.code}</strong></td>
                    <td>{formatDecimal(inventory.reserved_quantity)} {inventory.item?.unit?.code}</td>
                    <td>{formatDecimal(inventory.damaged_quantity)} {inventory.item?.unit?.code}</td>
                    <td><span className={`status-badge ${inventory.status}`}>{formatLabel(inventory.status)}</span></td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </div>
    </section>
  );
}

export default InventoryListPage;
