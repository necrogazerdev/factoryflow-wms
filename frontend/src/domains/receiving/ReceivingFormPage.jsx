import { useEffect, useMemo, useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import masterDataApi from '../../services/masterDataApi.js';
import receivingApi from '../../services/receivingApi.js';

const blankItemRow = {
  item_id: '',
  expected_quantity: '',
  received_quantity: '',
  lot_number: '',
  expiry_date: '',
};

function ReceivingFormPage() {
  const navigate = useNavigate();
  const [suppliers, setSuppliers] = useState([]);
  const [items, setItems] = useState([]);
  const [form, setForm] = useState({
    supplier_id: '',
    received_date: new Date().toISOString().slice(0, 10),
    remarks: '',
    items: [{ ...blankItemRow }],
  });
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');

  useEffect(() => {
    Promise.all([
      masterDataApi.list('suppliers', { status: 'active' }),
      masterDataApi.list('items', { status: 'active' }),
    ])
      .then(([supplierData, itemData]) => {
        setSuppliers(supplierData);
        setItems(itemData.filter((item) => ['raw_material', 'packaging_material'].includes(item.item_type)));
      })
      .catch(() => {
        setSuppliers([]);
        setItems([]);
      });
  }, []);

  const itemOptions = useMemo(
    () => items.map((item) => ({ value: item.id, label: `${item.sku} - ${item.name}`, item })),
    [items],
  );

  const handleHeaderChange = (event) => {
    const { name, value } = event.target;
    setForm((current) => ({ ...current, [name]: value }));
  };

  const handleItemChange = (index, event) => {
    const { name, value } = event.target;
    setForm((current) => {
      const nextItems = [...current.items];
      nextItems[index] = { ...nextItems[index], [name]: value };
      return { ...current, items: nextItems };
    });
  };

  const addItemRow = () => {
    setForm((current) => ({ ...current, items: [...current.items, { ...blankItemRow }] }));
  };

  const removeItemRow = (index) => {
    setForm((current) => ({
      ...current,
      items: current.items.filter((_, rowIndex) => rowIndex !== index),
    }));
  };

  const selectedItemFor = (row) => items.find((item) => String(item.id) === String(row.item_id));

  const handleSubmit = async (event) => {
    event.preventDefault();
    setSaving(true);
    setError('');

    const payload = {
      supplier_id: form.supplier_id,
      received_date: form.received_date,
      remarks: form.remarks,
      status: 'draft',
      items: form.items
        .filter((row) => row.item_id && row.received_quantity)
        .map((row) => {
          const selectedItem = selectedItemFor(row);
          return {
            item_id: row.item_id,
            unit_id: selectedItem?.unit_id,
            expected_quantity: row.expected_quantity || row.received_quantity,
            received_quantity: row.received_quantity,
            lot_number: row.lot_number,
            expiry_date: row.expiry_date,
          };
        }),
    };

    try {
      const created = await receivingApi.create(payload);
      navigate(`/receiving/${created.id}`);
    } catch (submitError) {
      setError(submitError.response?.data?.errors?.join(', ') || submitError.response?.data?.error || 'Failed to create receiving.');
    } finally {
      setSaving(false);
    }
  };

  return (
    <section className="page-section operation-page">
      <div className="page-heading master-data-heading">
        <div>
          <p>Warehouse Operation</p>
          <h1>New Raw Material Receiving</h1>
          <span>Create a supplier receiving record. Received items will be sent to incoming QC before put away.</span>
        </div>
        <Link className="btn btn-outline-secondary" to="/receiving">
          Back to Receiving
        </Link>
      </div>

      <form className="content-card shadow-sm master-data-form" onSubmit={handleSubmit}>
        <div className="content-card-header">
          <div>
            <p>Receiving Header</p>
            <h2>Supplier & Receiving Date</h2>
          </div>
          <span>Draft</span>
        </div>

        <div className="form-grid">
          <div className="form-field">
            <label className="form-label" htmlFor="supplier_id">Supplier</label>
            <select id="supplier_id" name="supplier_id" className="form-select" value={form.supplier_id} onChange={handleHeaderChange} required>
              <option value="">Select Supplier</option>
              {suppliers.map((supplier) => (
                <option key={supplier.id} value={supplier.id}>{supplier.code} - {supplier.name}</option>
              ))}
            </select>
          </div>
          <div className="form-field">
            <label className="form-label" htmlFor="received_date">Received Date</label>
            <input id="received_date" name="received_date" type="date" className="form-control" value={form.received_date} onChange={handleHeaderChange} required />
          </div>
          <div className="form-field full-width">
            <label className="form-label" htmlFor="remarks">Remarks</label>
            <textarea id="remarks" name="remarks" className="form-control" rows="3" value={form.remarks} onChange={handleHeaderChange} placeholder="Optional receiving notes..." />
          </div>
        </div>

        <div className="content-card-header mt-4">
          <div>
            <p>Receiving Items</p>
            <h2>Raw Materials / Packaging Materials</h2>
          </div>
          <button type="button" className="btn btn-outline-primary btn-sm" onClick={addItemRow}>Add Item</button>
        </div>

        <div className="receiving-item-list">
          {form.items.map((row, index) => {
            const selectedItem = selectedItemFor(row);
            return (
              <div className="receiving-item-row" key={`receiving-item-${index + 1}`}>
                <div className="form-field item-select-field">
                  <label className="form-label">Item</label>
                  <select name="item_id" className="form-select" value={row.item_id} onChange={(event) => handleItemChange(index, event)} required>
                    <option value="">Select Item</option>
                    {itemOptions.map((option) => (
                      <option key={option.value} value={option.value}>{option.label}</option>
                    ))}
                  </select>
                  {selectedItem && <small>{selectedItem.item_type} · Unit: {selectedItem.unit?.code}</small>}
                </div>
                <div className="form-field">
                  <label className="form-label">Expected Qty</label>
                  <input name="expected_quantity" type="number" min="0" step="0.001" className="form-control" value={row.expected_quantity} onChange={(event) => handleItemChange(index, event)} />
                </div>
                <div className="form-field">
                  <label className="form-label">Received Qty</label>
                  <input name="received_quantity" type="number" min="0.001" step="0.001" className="form-control" value={row.received_quantity} onChange={(event) => handleItemChange(index, event)} required />
                </div>
                <div className="form-field">
                  <label className="form-label">Lot Number</label>
                  <input name="lot_number" className="form-control" value={row.lot_number} onChange={(event) => handleItemChange(index, event)} required={Boolean(selectedItem?.track_lot)} />
                </div>
                <div className="form-field">
                  <label className="form-label">Expiry Date</label>
                  <input name="expiry_date" type="date" className="form-control" value={row.expiry_date} onChange={(event) => handleItemChange(index, event)} required={Boolean(selectedItem?.track_expiry)} />
                </div>
                <div className="receiving-row-action">
                  <button type="button" className="btn btn-outline-danger btn-sm" onClick={() => removeItemRow(index)} disabled={form.items.length === 1}>
                    Remove
                  </button>
                </div>
              </div>
            );
          })}
        </div>

        {error && <div className="alert alert-danger mt-3 mb-0">{error}</div>}

        <div className="form-actions">
          <Link className="btn btn-outline-secondary" to="/receiving">Cancel</Link>
          <button type="submit" className="btn btn-primary" disabled={saving}>{saving ? 'Saving...' : 'Create Receiving'}</button>
        </div>
      </form>
    </section>
  );
}

export default ReceivingFormPage;
