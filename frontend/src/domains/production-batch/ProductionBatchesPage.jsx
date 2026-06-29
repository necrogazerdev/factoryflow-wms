import { Fragment, useCallback, useEffect, useMemo, useState } from 'react';
import manufacturingApi from '../../services/manufacturingApi.js';
import { PRODUCTION_BATCH_STATUSES, formatDecimal, formatLabel } from '../manufacturing/manufacturingConstants.js';

function ProductionBatchesPage() {
  const [batches, setBatches] = useState([]);
  const [loading, setLoading] = useState(false);
  const [actionId, setActionId] = useState(null);
  const [expandedId, setExpandedId] = useState(null);
  const [filters, setFilters] = useState({ q: '', status: '' });
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');

  const fetchData = useCallback(async () => {
    setLoading(true);
    setError('');

    try {
      const data = await manufacturingApi.productionBatches(filters);
      setBatches(data);
    } catch (fetchError) {
      setError(fetchError.response?.data?.error || 'Failed to load production batches.');
    } finally {
      setLoading(false);
    }
  }, [filters]);

  useEffect(() => {
    fetchData();
  }, [fetchData]);

  const stats = useMemo(() => ({
    total: batches.length,
    materialIssued: batches.filter((batch) => batch.status === 'material_issued').length,
    inProgress: batches.filter((batch) => batch.status === 'in_progress').length,
    completed: batches.filter((batch) => batch.status === 'completed').length,
  }), [batches]);

  const runAction = async (batch, action) => {
    setActionId(batch.id);
    setError('');
    setSuccess('');

    try {
      if (action === 'start') {
        await manufacturingApi.startProductionBatch(batch.id);
        setSuccess(`${batch.batch_number} started.`);
      } else {
        await manufacturingApi.cancelProductionBatch(batch.id);
        setSuccess(`${batch.batch_number} cancelled.`);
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
          <p>Manufacturing Operation</p>
          <h1>Production Batches</h1>
          <span>Track WIP batches created after material issue. Finished Goods Receipt will continue from this batch in the next phase.</span>
        </div>
        <button type="button" className="btn btn-outline-secondary" onClick={fetchData} disabled={loading}>Refresh</button>
      </div>

      <div className="stats-grid receiving-summary-grid">
        <div className="stat-card shadow-sm"><span>Total Batches</span><strong>{stats.total}</strong><small>Production batch records.</small></div>
        <div className="stat-card shadow-sm"><span>Material Issued</span><strong>{stats.materialIssued}</strong><small>Materials already moved to WIP.</small></div>
        <div className="stat-card shadow-sm"><span>In Progress</span><strong>{stats.inProgress}</strong><small>Production currently running.</small></div>
        <div className="stat-card shadow-sm"><span>Completed</span><strong>{stats.completed}</strong><small>Finished production batches.</small></div>
      </div>

      {error && <div className="alert alert-danger">{error}</div>}
      {success && <div className="alert alert-success">{success}</div>}

      <div className="content-card shadow-sm master-data-list">
        <div className="master-data-toolbar">
          <div>
            <strong>{batches.length} batch(es)</strong>
            <span>Review batch output target and material consumption.</span>
          </div>
          <div className="master-data-filters">
            <input className="form-control" placeholder="Search batch/request/product..." value={filters.q} onChange={(event) => setFilters((current) => ({ ...current, q: event.target.value }))} />
            <select className="form-select" value={filters.status} onChange={(event) => setFilters((current) => ({ ...current, status: event.target.value }))}>
              {PRODUCTION_BATCH_STATUSES.map((status) => <option key={status.value} value={status.value}>{status.label}</option>)}
            </select>
          </div>
        </div>

        <div className="table-responsive">
          <table className="table master-data-table align-middle">
            <thead>
              <tr>
                <th>Batch</th>
                <th>Request</th>
                <th>Product</th>
                <th>Target</th>
                <th>Status</th>
                <th className="text-end">Action</th>
              </tr>
            </thead>
            <tbody>
              {loading ? (
                <tr><td colSpan="6">Loading production batches...</td></tr>
              ) : batches.length === 0 ? (
                <tr><td colSpan="6">No production batches found. Issue materials first to create a batch.</td></tr>
              ) : batches.map((batch) => (
                <Fragment key={batch.id}>
                  <tr>
                    <td><strong>{batch.batch_number}</strong><span>{batch.start_date || 'No start date'}</span></td>
                    <td><strong>{batch.production_request?.request_number}</strong><span>{batch.material_issue?.issue_number || '-'}</span></td>
                    <td><strong>{batch.finished_good?.sku}</strong><span>{batch.finished_good?.name}</span></td>
                    <td>{formatDecimal(batch.target_quantity)} {batch.finished_good?.unit?.code}</td>
                    <td><span className={`status-badge ${batch.status}`}>{formatLabel(batch.status)}</span></td>
                    <td>
                      <div className="table-actions">
                        <button type="button" className="btn btn-sm btn-light" onClick={() => setExpandedId(expandedId === batch.id ? null : batch.id)}>{expandedId === batch.id ? 'Hide' : 'Detail'}</button>
                        <button type="button" className="btn btn-sm btn-primary" disabled={actionId === batch.id || batch.status !== 'material_issued'} onClick={() => runAction(batch, 'start')}>Start</button>
                        <button type="button" className="btn btn-sm btn-outline-danger" disabled={actionId === batch.id || ['completed', 'cancelled'].includes(batch.status)} onClick={() => runAction(batch, 'cancel')}>Cancel</button>
                      </div>
                    </td>
                  </tr>
                  {expandedId === batch.id && (
                    <tr className="expanded-row">
                      <td colSpan="6">
                        <div className="table-responsive">
                          <table className="table table-sm mb-0">
                            <thead><tr><th>Material</th><th>Used Qty</th><th>Lot</th><th>Expiry</th></tr></thead>
                            <tbody>
                              {batch.materials?.map((material) => (
                                <tr key={material.id}>
                                  <td><strong>{material.item?.sku}</strong><span>{material.item?.name}</span></td>
                                  <td>{formatDecimal(material.quantity_used)} {material.unit?.code}</td>
                                  <td>{material.lot_number || '-'}</td>
                                  <td>{material.expiry_date || '-'}</td>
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

export default ProductionBatchesPage;
