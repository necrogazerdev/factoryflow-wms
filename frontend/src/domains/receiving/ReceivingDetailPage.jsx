import { useCallback, useEffect, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import receivingApi from '../../services/receivingApi.js';
import { formatDecimal, formatStatus } from './receivingConstants.js';

function ReceivingDetailPage() {
  const { id } = useParams();
  const [receiving, setReceiving] = useState(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const fetchReceiving = useCallback(async () => {
    setLoading(true);
    setError('');

    try {
      const data = await receivingApi.show(id);
      setReceiving(data);
    } catch (fetchError) {
      setError(fetchError.response?.data?.error || 'Failed to load receiving detail.');
    } finally {
      setLoading(false);
    }
  }, [id]);

  useEffect(() => {
    fetchReceiving();
  }, [fetchReceiving]);

  const handleSubmitToQc = async () => {
    const confirmed = window.confirm('Submit this receiving to Incoming QC?');
    if (!confirmed) return;

    setLoading(true);
    setError('');

    try {
      const data = await receivingApi.submit(id);
      setReceiving(data);
    } catch (submitError) {
      setError(submitError.response?.data?.errors?.join(', ') || submitError.response?.data?.error || 'Failed to submit receiving.');
    } finally {
      setLoading(false);
    }
  };

  if (loading && !receiving) {
    return <section className="page-section"><div className="content-card">Loading receiving detail...</div></section>;
  }

  if (!receiving) {
    return <section className="page-section"><div className="alert alert-danger">{error || 'Receiving not found.'}</div></section>;
  }

  return (
    <section className="page-section operation-page">
      <div className="page-heading master-data-heading">
        <div>
          <p>Receiving Detail</p>
          <h1>{receiving.receiving_number}</h1>
          <span>{receiving.supplier?.name} · Received on {receiving.received_date}</span>
        </div>
        <div className="page-actions">
          <Link className="btn btn-outline-secondary" to="/receiving">Back</Link>
          {receiving.status === 'draft' && (
            <button type="button" className="btn btn-primary" onClick={handleSubmitToQc} disabled={loading}>Submit to QC</button>
          )}
          {['qc_pending', 'partially_accepted'].includes(receiving.status) && (
            <Link className="btn btn-primary" to="/qc">Open Incoming QC</Link>
          )}
        </div>
      </div>

      {error && <div className="alert alert-danger">{error}</div>}

      <div className="stats-grid receiving-summary-grid">
        <div className="stat-card"><span>Status</span><strong>{formatStatus(receiving.status)}</strong><small>Receiving lifecycle</small></div>
        <div className="stat-card"><span>Total Items</span><strong>{receiving.total_items}</strong><small>Line items received</small></div>
        <div className="stat-card"><span>Accepted Qty</span><strong>{formatDecimal(receiving.total_accepted_quantity)}</strong><small>Passed incoming QC</small></div>
        <div className="stat-card"><span>Rejected Qty</span><strong>{formatDecimal(receiving.total_rejected_quantity)}</strong><small>Rejected by QC</small></div>
      </div>

      <div className="content-card shadow-sm mt-3">
        <div className="content-card-header">
          <div>
            <p>Incoming Materials</p>
            <h2>Receiving Items</h2>
          </div>
          <span>{receiving.items?.length || 0} items</span>
        </div>

        <div className="table-responsive">
          <table className="table master-data-table align-middle">
            <thead>
              <tr>
                <th>SKU</th>
                <th>Item</th>
                <th>Expected</th>
                <th>Received</th>
                <th>Accepted</th>
                <th>Rejected</th>
                <th>Lot</th>
                <th>Expiry</th>
                <th>QC Status</th>
              </tr>
            </thead>
            <tbody>
              {(receiving.items || []).map((row) => (
                <tr key={row.id}>
                  <td><strong>{row.item?.sku}</strong></td>
                  <td>{row.item?.name}</td>
                  <td>{formatDecimal(row.expected_quantity)} {row.unit?.code}</td>
                  <td>{formatDecimal(row.received_quantity)} {row.unit?.code}</td>
                  <td>{formatDecimal(row.accepted_quantity)} {row.unit?.code}</td>
                  <td>{formatDecimal(row.rejected_quantity)} {row.unit?.code}</td>
                  <td>{row.lot_number || '-'}</td>
                  <td>{row.expiry_date || '-'}</td>
                  <td><span className={`status-badge ${row.qc_status}`}>{formatStatus(row.qc_status)}</span></td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </section>
  );
}

export default ReceivingDetailPage;
