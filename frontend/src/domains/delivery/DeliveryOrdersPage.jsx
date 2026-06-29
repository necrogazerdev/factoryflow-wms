import { Fragment, useCallback, useEffect, useMemo, useState } from 'react';
import deliveryApi from '../../services/deliveryApi.js';
import inventoryApi from '../../services/inventoryApi.js';
import { DELIVERY_ORDER_STATUSES, formatDecimal, formatLabel } from '../manufacturing/manufacturingConstants.js';

const emptyForm = {
  customer_name: '',
  customer_phone: '',
  delivery_address: '',
  notes: '',
  inventory_id: '',
  requested_quantity: '',
};

function DeliveryOrdersPage() {
  const [orders, setOrders] = useState([]);
  const [fgInventories, setFgInventories] = useState([]);
  const [form, setForm] = useState(emptyForm);
  const [filters, setFilters] = useState({ q: '', status: '' });
  const [expandedId, setExpandedId] = useState(null);
  const [loading, setLoading] = useState(false);
  const [saving, setSaving] = useState(false);
  const [actionId, setActionId] = useState(null);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');

  const fetchData = useCallback(async () => {
    setLoading(true);
    setError('');

    try {
      const [orderData, inventoryData] = await Promise.all([
        deliveryApi.deliveryOrders(filters),
        inventoryApi.inventories({ inventory_type: 'finished_good', status: 'active' }),
      ]);
      setOrders(orderData);
      setFgInventories(inventoryData.filter((inventory) => Number(inventory.available_quantity || 0) > 0));
    } catch (fetchError) {
      setError(fetchError.response?.data?.error || 'Failed to load delivery data.');
    } finally {
      setLoading(false);
    }
  }, [filters]);

  useEffect(() => {
    fetchData();
  }, [fetchData]);

  const stats = useMemo(() => ({
    total: orders.length,
    draft: orders.filter((order) => order.status === 'draft').length,
    reserved: orders.filter((order) => order.status === 'reserved').length,
    shipped: orders.filter((order) => order.status === 'shipped').length,
  }), [orders]);

  const selectedInventory = fgInventories.find((inventory) => String(inventory.id) === String(form.inventory_id));

  const updateForm = (field, value) => {
    setForm((current) => ({ ...current, [field]: value }));
  };

  const createOrder = async (event) => {
    event.preventDefault();
    setSaving(true);
    setError('');
    setSuccess('');

    try {
      const order = await deliveryApi.createDeliveryOrder({
        customer_name: form.customer_name,
        customer_phone: form.customer_phone,
        delivery_address: form.delivery_address,
        notes: form.notes,
        items: [
          {
            inventory_id: form.inventory_id,
            requested_quantity: form.requested_quantity,
          },
        ],
      });
      setSuccess(`${order.delivery_number} created. Reserve stock before shipping.`);
      setForm(emptyForm);
      await fetchData();
    } catch (createError) {
      setError(createError.response?.data?.errors?.join(', ') || createError.response?.data?.error || 'Failed to create delivery order.');
    } finally {
      setSaving(false);
    }
  };

  const runAction = async (order, action) => {
    setActionId(`${action}-${order.id}`);
    setError('');
    setSuccess('');

    try {
      let updatedOrder;
      if (action === 'reserve') {
        updatedOrder = await deliveryApi.reserveDeliveryOrder(order.id);
        setSuccess(`${updatedOrder.delivery_number} reserved.`);
      } else if (action === 'ship') {
        updatedOrder = await deliveryApi.shipDeliveryOrder(order.id);
        setSuccess(`${updatedOrder.delivery_number} shipped.`);
      } else {
        updatedOrder = await deliveryApi.cancelDeliveryOrder(order.id);
        setSuccess(`${updatedOrder.delivery_number} cancelled.`);
      }
      await fetchData();
    } catch (actionError) {
      setError(actionError.response?.data?.errors?.join(', ') || actionError.response?.data?.error || 'Action failed.');
    } finally {
      setActionId(null);
    }
  };

  return (
    <section className="page-section operation-page">
      <div className="page-heading master-data-heading">
        <div>
          <p>Outbound Operation</p>
          <h1>Delivery Orders</h1>
          <span>Create finished goods delivery orders, reserve stock, and mark shipments as shipped.</span>
        </div>
        <button type="button" className="btn btn-outline-secondary" onClick={fetchData} disabled={loading}>Refresh</button>
      </div>

      <div className="stats-grid receiving-summary-grid">
        <div className="stat-card shadow-sm"><span>Total Orders</span><strong>{stats.total}</strong><small>Delivery orders created.</small></div>
        <div className="stat-card shadow-sm"><span>Draft</span><strong>{stats.draft}</strong><small>Waiting stock reservation.</small></div>
        <div className="stat-card shadow-sm"><span>Reserved</span><strong>{stats.reserved}</strong><small>Stock reserved for delivery.</small></div>
        <div className="stat-card shadow-sm"><span>Shipped</span><strong>{stats.shipped}</strong><small>Finished goods shipped.</small></div>
      </div>

      {error && <div className="alert alert-danger">{error}</div>}
      {success && <div className="alert alert-success">{success}</div>}

      <div className="content-card shadow-sm mb-4">
        <div className="content-card-header">
          <div>
            <p>New Delivery</p>
            <h2>Create Delivery Order</h2>
          </div>
          <span>{fgInventories.length} available FG lot(s)</span>
        </div>

        <form className="row g-3" onSubmit={createOrder}>
          <div className="col-md-3"><label className="form-label">Customer Name</label><input className="form-control" value={form.customer_name} onChange={(event) => updateForm('customer_name', event.target.value)} required /></div>
          <div className="col-md-2"><label className="form-label">Phone</label><input className="form-control" value={form.customer_phone} onChange={(event) => updateForm('customer_phone', event.target.value)} /></div>
          <div className="col-md-3"><label className="form-label">Finished Goods Inventory</label><select className="form-select" value={form.inventory_id} onChange={(event) => updateForm('inventory_id', event.target.value)} required><option value="">Select FG stock</option>{fgInventories.map((inventory) => <option key={inventory.id} value={inventory.id}>{inventory.item?.sku} - {inventory.location?.full_code} - {formatDecimal(inventory.available_quantity)} {inventory.item?.unit?.code}</option>)}</select></div>
          <div className="col-md-2"><label className="form-label">Qty</label><input className="form-control" type="number" min="0" value={form.requested_quantity} onChange={(event) => updateForm('requested_quantity', event.target.value)} required /><small>Available: {selectedInventory ? formatDecimal(selectedInventory.available_quantity) : '-'}</small></div>
          <div className="col-md-2 d-flex align-items-end"><button type="submit" className="btn btn-primary w-100" disabled={saving}>{saving ? 'Saving...' : 'Create Order'}</button></div>
          <div className="col-md-8"><label className="form-label">Delivery Address</label><input className="form-control" value={form.delivery_address} onChange={(event) => updateForm('delivery_address', event.target.value)} /></div>
          <div className="col-md-4"><label className="form-label">Notes</label><input className="form-control" value={form.notes} onChange={(event) => updateForm('notes', event.target.value)} /></div>
        </form>
      </div>

      <div className="content-card shadow-sm master-data-list">
        <div className="master-data-toolbar">
          <div>
            <strong>{orders.length} delivery order(s)</strong>
            <span>Reserve and ship finished goods from inventory.</span>
          </div>
          <div className="master-data-filters">
            <input className="form-control" placeholder="Search delivery/customer..." value={filters.q} onChange={(event) => setFilters((current) => ({ ...current, q: event.target.value }))} />
            <select className="form-select" value={filters.status} onChange={(event) => setFilters((current) => ({ ...current, status: event.target.value }))}>
              {DELIVERY_ORDER_STATUSES.map((status) => <option key={status.value} value={status.value}>{status.label}</option>)}
            </select>
          </div>
        </div>

        <div className="table-responsive">
          <table className="table master-data-table align-middle">
            <thead><tr><th>Delivery</th><th>Customer</th><th>Items</th><th>Status</th><th>Timeline</th><th className="text-end">Action</th></tr></thead>
            <tbody>
              {loading ? (
                <tr><td colSpan="6">Loading delivery orders...</td></tr>
              ) : orders.length === 0 ? (
                <tr><td colSpan="6">No delivery orders found.</td></tr>
              ) : orders.map((order) => (
                <Fragment key={order.id}>
                  <tr>
                    <td><strong>{order.delivery_number}</strong><span>{order.created_at ? new Date(order.created_at).toLocaleDateString() : '-'}</span></td>
                    <td><strong>{order.customer_name}</strong><span>{order.customer_phone || '-'}</span></td>
                    <td>{order.total_items} item row(s)</td>
                    <td><span className={`status-badge ${order.status}`}>{formatLabel(order.status)}</span></td>
                    <td><strong>{order.reserved_at ? 'Reserved' : 'Not reserved'}</strong><span>{order.shipped_at ? 'Shipped' : 'Not shipped'}</span></td>
                    <td>
                      <div className="table-actions">
                        <button type="button" className="btn btn-sm btn-light" onClick={() => setExpandedId(expandedId === order.id ? null : order.id)}>{expandedId === order.id ? 'Hide' : 'Detail'}</button>
                        <button type="button" className="btn btn-sm btn-primary" disabled={order.status !== 'draft' || actionId === `reserve-${order.id}`} onClick={() => runAction(order, 'reserve')}>Reserve</button>
                        <button type="button" className="btn btn-sm btn-success" disabled={order.status !== 'reserved' || actionId === `ship-${order.id}`} onClick={() => runAction(order, 'ship')}>Ship</button>
                        <button type="button" className="btn btn-sm btn-outline-danger" disabled={order.status === 'shipped' || order.status === 'cancelled' || actionId === `cancel-${order.id}`} onClick={() => runAction(order, 'cancel')}>Cancel</button>
                      </div>
                    </td>
                  </tr>
                  {expandedId === order.id && (
                    <tr className="expanded-row">
                      <td colSpan="6">
                        <div className="table-responsive">
                          <table className="table table-sm mb-0">
                            <thead><tr><th>Item</th><th>Requested</th><th>Reserved</th><th>Shipped</th><th>Lot / Expiry</th><th>Location</th><th>Status</th></tr></thead>
                            <tbody>
                              {order.items?.map((item) => (
                                <tr key={item.id}>
                                  <td><strong>{item.item?.sku}</strong><span>{item.item?.name}</span></td>
                                  <td>{formatDecimal(item.requested_quantity)} {item.unit?.code}</td>
                                  <td>{formatDecimal(item.reserved_quantity)} {item.unit?.code}</td>
                                  <td>{formatDecimal(item.shipped_quantity)} {item.unit?.code}</td>
                                  <td><strong>{item.lot_number || '-'}</strong><span>{item.expiry_date || '-'}</span></td>
                                  <td>{item.location?.full_code || '-'}</td>
                                  <td><span className={`status-badge ${item.status}`}>{formatLabel(item.status)}</span></td>
                                </tr>
                              ))}
                            </tbody>
                          </table>
                        </div>
                      </td>
                    </tr>
                  )}
                </Fragment>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </section>
  );
}

export default DeliveryOrdersPage;
