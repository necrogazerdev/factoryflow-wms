import { useCallback, useEffect, useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import receivingApi from '../../services/receivingApi.js';
import { formatDecimal, formatStatus } from '../receiving/receivingConstants.js';

function IncomingQcPage() {
  const [receivings, setReceivings] = useState([]);
  const [qcForms, setQcForms] = useState({});
  const [loading, setLoading] = useState(false);
  const [savingItemId, setSavingItemId] = useState(null);
  const [error, setError] = useState('');

  const fetchQcQueue = useCallback(async () => {
    setLoading(true);
    setError('');

    try {
      const data = await receivingApi.list({ status: 'qc_pending' });
      setReceivings(data);
    } catch (fetchError) {
      setError(fetchError.response?.data?.error || 'Failed to load incoming QC queue.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    fetchQcQueue();
  }, [fetchQcQueue]);

  const pendingItems = useMemo(
    () => receivings.flatMap((receiving) =>
      (receiving.items || [])
        .filter((item) => item.qc_status === 'pending')
        .map((item) => ({ ...item, receiving })),
    ),
    [receivings],
  );

  const checkedItems = useMemo(
    () => receivings.flatMap((receiving) =>
      (receiving.items || [])
        .filter((item) => item.qc_status !== 'pending')
        .map((item) => ({ ...item, receiving })),
    ),
    [receivings],
  );

  const handleQcChange = (itemId, field, value) => {
    setQcForms((current) => ({
      ...current,
      [itemId]: {
        accepted_quantity: '',
        rejected_quantity: '',
        notes: '',
        ...(current[itemId] || {}),
        [field]: value,
      },
    }));
  };

  const applyQuickDecision = (item, decision) => {
    if (decision === 'pass') {
      handleQcChange(item.id, 'accepted_quantity', item.received_quantity);
      handleQcChange(item.id, 'rejected_quantity', 0);
    } else if (decision === 'reject') {
      handleQcChange(item.id, 'accepted_quantity', 0);
      handleQcChange(item.id, 'rejected_quantity', item.received_quantity);
    }
  };

  const submitQc = async (item) => {
    const form = qcForms[item.id] || {};
    setSavingItemId(item.id);
    setError('');

    try {
      await receivingApi.incomingQc(item.id, {
        accepted_quantity: form.accepted_quantity || 0,
        rejected_quantity: form.rejected_quantity || 0,
        notes: form.notes || '',
      });
      setQcForms((current) => {
        const next = { ...current };
        delete next[item.id];
        return next;
      });
      await fetchQcQueue();
    } catch (submitError) {
      setError(submitError.response?.data?.errors?.join(', ') || submitError.response?.data?.error || 'Failed to submit incoming QC result.');
    } finally {
      setSavingItemId(null);
    }
  };

  return (
    <section className="page-section operation-page">
      <div className="page-heading master-data-heading">
        <div>
          <p>Quality Control</p>
          <h1>Incoming QC</h1>
          <span>Inspect raw materials and packaging materials from suppliers before they are available for put away.</span>
        </div>
        <button type="button" className="btn btn-outline-secondary" onClick={fetchQcQueue}>Refresh Queue</button>
      </div>

      {error && <div className="alert alert-danger">{error}</div>}

      <div className="content-card shadow-sm master-data-list">
        <div className="master-data-toolbar">
          <div>
            <strong>{pendingItems.length} pending QC items</strong>
            <span>Use pass, reject, or partial pass by filling accepted and rejected quantities.</span>
          </div>
        </div>

        <div className="table-responsive">
          <table className="table master-data-table align-middle incoming-qc-table">
            <thead>
              <tr>
                <th>Receiving</th>
                <th>Supplier</th>
                <th>Item</th>
                <th>Received</th>
                <th>Lot / Expiry</th>
                <th>Accepted Qty</th>
                <th>Rejected Qty</th>
                <th>QC Notes</th>
                <th className="text-end">Action</th>
              </tr>
            </thead>
            <tbody>
              {loading ? (
                <tr><td colSpan="9">Loading QC queue...</td></tr>
              ) : pendingItems.length === 0 ? (
                <tr><td colSpan="9">No pending incoming QC items.</td></tr>
              ) : (
                pendingItems.map((item) => {
                  const form = qcForms[item.id] || {};
                  return (
                    <tr key={item.id}>
                      <td><Link to={`/receiving/${item.receiving.id}`}>{item.receiving.receiving_number}</Link></td>
                      <td>{item.receiving.supplier?.name || '-'}</td>
                      <td><strong>{item.item?.sku}</strong><br /><span>{item.item?.name}</span></td>
                      <td>{formatDecimal(item.received_quantity)} {item.unit?.code}</td>
                      <td>{item.lot_number || '-'}<br /><span>{item.expiry_date || '-'}</span></td>
                      <td>
                        <input type="number" min="0" step="0.001" className="form-control form-control-sm" value={form.accepted_quantity ?? ''} onChange={(event) => handleQcChange(item.id, 'accepted_quantity', event.target.value)} />
                      </td>
                      <td>
                        <input type="number" min="0" step="0.001" className="form-control form-control-sm" value={form.rejected_quantity ?? ''} onChange={(event) => handleQcChange(item.id, 'rejected_quantity', event.target.value)} />
                      </td>
                      <td>
                        <input type="text" className="form-control form-control-sm" placeholder="Optional notes" value={form.notes ?? ''} onChange={(event) => handleQcChange(item.id, 'notes', event.target.value)} />
                      </td>
                      <td className="text-end">
                        <div className="table-actions qc-actions">
                          <button type="button" className="btn btn-sm btn-outline-success" onClick={() => applyQuickDecision(item, 'pass')}>Pass</button>
                          <button type="button" className="btn btn-sm btn-outline-danger" onClick={() => applyQuickDecision(item, 'reject')}>Reject</button>
                          <button type="button" className="btn btn-sm btn-primary" onClick={() => submitQc(item)} disabled={savingItemId === item.id}>{savingItemId === item.id ? 'Saving...' : 'Submit'}</button>
                        </div>
                      </td>
                    </tr>
                  );
                })
              )}
            </tbody>
          </table>
        </div>
      </div>

      <div className="content-card shadow-sm mt-3">
        <div className="content-card-header">
          <div>
            <p>Recently Checked</p>
            <h2>Incoming QC Results in Current Queue</h2>
          </div>
          <span>{checkedItems.length} checked</span>
        </div>
        {checkedItems.length === 0 ? (
          <p className="text-muted mb-0">Checked items will appear here after QC submission.</p>
        ) : (
          <div className="table-responsive">
            <table className="table master-data-table align-middle">
              <thead>
                <tr>
                  <th>Receiving</th>
                  <th>Item</th>
                  <th>Accepted</th>
                  <th>Rejected</th>
                  <th>Status</th>
                </tr>
              </thead>
              <tbody>
                {checkedItems.map((item) => (
                  <tr key={item.id}>
                    <td>{item.receiving.receiving_number}</td>
                    <td>{item.item?.sku} - {item.item?.name}</td>
                    <td>{formatDecimal(item.accepted_quantity)} {item.unit?.code}</td>
                    <td>{formatDecimal(item.rejected_quantity)} {item.unit?.code}</td>
                    <td><span className={`status-badge ${item.qc_status}`}>{formatStatus(item.qc_status)}</span></td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </section>
  );
}

export default IncomingQcPage;
