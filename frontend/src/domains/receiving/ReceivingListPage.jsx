import { useCallback, useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import receivingApi from '../../services/receivingApi.js';
import { formatDecimal, formatStatus, RECEIVING_STATUS_OPTIONS } from './receivingConstants.js';

function ReceivingListPage() {
  const [receivings, setReceivings] = useState([]);
  const [search, setSearch] = useState('');
  const [status, setStatus] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const fetchReceivings = useCallback(async () => {
    setLoading(true);
    setError('');

    try {
      const data = await receivingApi.list({
        q: search || undefined,
        status: status || undefined,
      });
      setReceivings(data);
    } catch (fetchError) {
      setError(fetchError.response?.data?.error || 'Failed to load receiving data.');
    } finally {
      setLoading(false);
    }
  }, [search, status]);

  useEffect(() => {
    fetchReceivings();
  }, [fetchReceivings]);

  const handleSubmitToQc = async (receivingId) => {
    const confirmed = window.confirm('Submit this receiving to Incoming QC?');
    if (!confirmed) return;

    setLoading(true);
    setError('');

    try {
      await receivingApi.submit(receivingId);
      await fetchReceivings();
    } catch (submitError) {
      setError(submitError.response?.data?.errors?.join(', ') || submitError.response?.data?.error || 'Failed to submit receiving.');
    } finally {
      setLoading(false);
    }
  };

  return (
    <section className="page-section operation-page">
      <div className="page-heading master-data-heading">
        <div>
          <p>Warehouse Operation</p>
          <h1>Raw Material Receiving</h1>
          <span>Record incoming raw materials and packaging materials before they move into incoming QC.</span>
        </div>
        <Link className="btn btn-primary" to="/receiving/new">
          New Receiving
        </Link>
      </div>

      <div className="content-card shadow-sm master-data-list">
        <div className="master-data-toolbar">
          <div>
            <strong>{receivings.length} receivings</strong>
            <span>Track supplier receiving, item count, QC progress, and accepted/rejected quantities.</span>
          </div>
          <div className="master-data-filters">
            <input
              type="search"
              className="form-control"
              placeholder="Search receiving/supplier..."
              value={search}
              onChange={(event) => setSearch(event.target.value)}
            />
            <select className="form-select" value={status} onChange={(event) => setStatus(event.target.value)}>
              <option value="">All Status</option>
              {RECEIVING_STATUS_OPTIONS.map((option) => (
                <option key={option.value} value={option.value}>
                  {option.label}
                </option>
              ))}
            </select>
            <button type="button" className="btn btn-outline-secondary" onClick={fetchReceivings}>
              Refresh
            </button>
          </div>
        </div>

        {error && <div className="alert alert-danger m-3">{error}</div>}

        <div className="table-responsive">
          <table className="table master-data-table align-middle">
            <thead>
              <tr>
                <th>Receiving No</th>
                <th>Supplier</th>
                <th>Date</th>
                <th>Status</th>
                <th>Items</th>
                <th>Received Qty</th>
                <th>Accepted</th>
                <th>Rejected</th>
                <th className="text-end">Action</th>
              </tr>
            </thead>
            <tbody>
              {loading ? (
                <tr>
                  <td colSpan="9">Loading receiving data...</td>
                </tr>
              ) : receivings.length === 0 ? (
                <tr>
                  <td colSpan="9">No receiving data found.</td>
                </tr>
              ) : (
                receivings.map((receiving) => (
                  <tr key={receiving.id}>
                    <td><strong>{receiving.receiving_number}</strong></td>
                    <td>{receiving.supplier?.name || '-'}</td>
                    <td>{receiving.received_date}</td>
                    <td><span className={`status-badge ${receiving.status}`}>{formatStatus(receiving.status)}</span></td>
                    <td>{receiving.total_items}</td>
                    <td>{formatDecimal(receiving.total_received_quantity)}</td>
                    <td>{formatDecimal(receiving.total_accepted_quantity)}</td>
                    <td>{formatDecimal(receiving.total_rejected_quantity)}</td>
                    <td className="text-end">
                      <div className="table-actions">
                        <Link className="btn btn-sm btn-outline-primary" to={`/receiving/${receiving.id}`}>
                          Detail
                        </Link>
                        {receiving.status === 'draft' && (
                          <button type="button" className="btn btn-sm btn-outline-success" onClick={() => handleSubmitToQc(receiving.id)}>
                            Submit QC
                          </button>
                        )}
                      </div>
                    </td>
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

export default ReceivingListPage;
