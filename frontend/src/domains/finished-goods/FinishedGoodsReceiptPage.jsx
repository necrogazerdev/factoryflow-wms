import { Fragment, useCallback, useEffect, useMemo, useState } from 'react';
import manufacturingApi from '../../services/manufacturingApi.js';
import masterDataApi from '../../services/masterDataApi.js';
import { FINISHED_GOODS_RECEIPT_STATUSES, formatDecimal, formatLabel } from '../manufacturing/manufacturingConstants.js';

const emptyOutputForm = {
  actual_quantity: '',
  rejected_quantity: '0',
  lot_number: '',
  expiry_date: '',
  notes: '',
};

const emptyQcForm = {
  passed_quantity: '',
  rejected_quantity: '0',
  location_id: '',
  notes: '',
};

function FinishedGoodsReceiptPage() {
  const [batches, setBatches] = useState([]);
  const [receipts, setReceipts] = useState([]);
  const [locations, setLocations] = useState([]);
  const [loading, setLoading] = useState(false);
  const [actionId, setActionId] = useState(null);
  const [expandedId, setExpandedId] = useState(null);
  const [outputForms, setOutputForms] = useState({});
  const [qcForms, setQcForms] = useState({});
  const [filters, setFilters] = useState({ q: '', status: '' });
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');

  const fetchData = useCallback(async () => {
    setLoading(true);
    setError('');

    try {
      const [batchData, receiptData, locationData] = await Promise.all([
        manufacturingApi.productionBatches({ status: 'in_progress' }),
        manufacturingApi.finishedGoodsReceipts(filters),
        masterDataApi.list('locations', { status: 'active' }),
      ]);
      setBatches(batchData);
      setReceipts(receiptData);
      setLocations(locationData.filter((location) => location.warehouse?.code === 'FG-WH'));
    } catch (fetchError) {
      setError(fetchError.response?.data?.error || 'Failed to load finished goods data.');
    } finally {
      setLoading(false);
    }
  }, [filters]);

  useEffect(() => {
    fetchData();
  }, [fetchData]);

  const stats = useMemo(() => ({
    activeBatches: batches.length,
    qcPending: receipts.filter((receipt) => receipt.status === 'qc_pending').length,
    completed: receipts.filter((receipt) => receipt.status === 'completed').length,
    rejected: receipts.filter((receipt) => receipt.status === 'rejected').length,
  }), [batches, receipts]);

  const updateOutputForm = (batchId, field, value) => {
    setOutputForms((current) => ({
      ...current,
      [batchId]: {
        ...emptyOutputForm,
        ...(current[batchId] || {}),
        [field]: value,
      },
    }));
  };

  const updateQcForm = (receiptId, field, value) => {
    setQcForms((current) => ({
      ...current,
      [receiptId]: {
        ...emptyQcForm,
        ...(current[receiptId] || {}),
        [field]: value,
      },
    }));
  };

  const completeProduction = async (batch) => {
    const payload = { ...emptyOutputForm, ...(outputForms[batch.id] || {}) };
    setActionId(`batch-${batch.id}`);
    setError('');
    setSuccess('');

    try {
      const result = await manufacturingApi.completeProductionBatch(batch.id, payload);
      setSuccess(`${result.finished_goods_receipt?.receipt_number || batch.batch_number} created and moved to Final QC.`);
      await fetchData();
    } catch (completeError) {
      setError(completeError.response?.data?.errors?.join(', ') || completeError.response?.data?.error || 'Failed to complete production batch.');
    } finally {
      setActionId(null);
    }
  };

  const applyFinalQc = async (receipt) => {
    const payload = { ...emptyQcForm, ...(qcForms[receipt.id] || {}) };
    setActionId(`receipt-${receipt.id}`);
    setError('');
    setSuccess('');

    try {
      const updatedReceipt = await manufacturingApi.finalQcReceipt(receipt.id, payload);
      setSuccess(`${updatedReceipt.receipt_number} final QC completed.`);
      await fetchData();
    } catch (qcError) {
      setError(qcError.response?.data?.errors?.join(', ') || qcError.response?.data?.error || 'Failed to apply final QC.');
    } finally {
      setActionId(null);
    }
  };

  return (
    <section className="page-section operation-page">
      <div className="page-heading master-data-heading">
        <div>
          <p>Final MVP Flow</p>
          <h1>Finished Goods Receipt & Final QC</h1>
          <span>Complete production batches, inspect finished goods, and move QC-passed output into finished goods inventory.</span>
        </div>
        <button type="button" className="btn btn-outline-secondary" onClick={fetchData} disabled={loading}>Refresh</button>
      </div>

      <div className="stats-grid receiving-summary-grid">
        <div className="stat-card shadow-sm"><span>Active Batches</span><strong>{stats.activeBatches}</strong><small>Ready to record actual production output.</small></div>
        <div className="stat-card shadow-sm"><span>Final QC Pending</span><strong>{stats.qcPending}</strong><small>Finished goods waiting for inspection.</small></div>
        <div className="stat-card shadow-sm"><span>QC Completed</span><strong>{stats.completed}</strong><small>Passed goods available in FG inventory.</small></div>
        <div className="stat-card shadow-sm"><span>Rejected Receipts</span><strong>{stats.rejected}</strong><small>Receipts rejected during final QC.</small></div>
      </div>

      {error && <div className="alert alert-danger">{error}</div>}
      {success && <div className="alert alert-success">{success}</div>}

      <div className="content-card shadow-sm master-data-list">
        <div className="master-data-toolbar">
          <div>
            <strong>{batches.length} active production batch(es)</strong>
            <span>Record actual output to create a finished goods receipt.</span>
          </div>
        </div>

        <div className="table-responsive">
          <table className="table master-data-table align-middle">
            <thead><tr><th>Batch</th><th>Product</th><th>Target</th><th>Actual Output</th><th>Rejected</th><th>Lot / Expiry</th><th className="text-end">Action</th></tr></thead>
            <tbody>
              {loading ? (
                <tr><td colSpan="7">Loading active production batches...</td></tr>
              ) : batches.length === 0 ? (
                <tr><td colSpan="7">No active production batch. Start a production batch first.</td></tr>
              ) : batches.map((batch) => {
                const form = { ...emptyOutputForm, ...(outputForms[batch.id] || {}) };
                return (
                  <tr key={batch.id}>
                    <td><strong>{batch.batch_number}</strong><span>{formatLabel(batch.status)}</span></td>
                    <td><strong>{batch.finished_good?.sku}</strong><span>{batch.finished_good?.name}</span></td>
                    <td>{formatDecimal(batch.target_quantity)} {batch.finished_good?.unit?.code}</td>
                    <td><input className="form-control form-control-sm" type="number" min="0" value={form.actual_quantity} onChange={(event) => updateOutputForm(batch.id, 'actual_quantity', event.target.value)} placeholder="480" /></td>
                    <td><input className="form-control form-control-sm" type="number" min="0" value={form.rejected_quantity} onChange={(event) => updateOutputForm(batch.id, 'rejected_quantity', event.target.value)} placeholder="0" /></td>
                    <td>
                      <input className="form-control form-control-sm mb-2" value={form.lot_number} onChange={(event) => updateOutputForm(batch.id, 'lot_number', event.target.value)} placeholder="LOT-FG-..." />
                      <input className="form-control form-control-sm" type="date" value={form.expiry_date} onChange={(event) => updateOutputForm(batch.id, 'expiry_date', event.target.value)} />
                    </td>
                    <td>
                      <div className="table-actions">
                        <button type="button" className="btn btn-sm btn-primary" disabled={actionId === `batch-${batch.id}`} onClick={() => completeProduction(batch)}>
                          {actionId === `batch-${batch.id}` ? 'Saving...' : 'Create Receipt'}
                        </button>
                      </div>
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      </div>

      <div className="content-card shadow-sm master-data-list mt-4">
        <div className="master-data-toolbar">
          <div>
            <strong>{receipts.length} finished goods receipt(s)</strong>
            <span>Apply final QC result to release finished goods inventory.</span>
          </div>
          <div className="master-data-filters">
            <input className="form-control" placeholder="Search receipt, batch, product, lot..." value={filters.q} onChange={(event) => setFilters((current) => ({ ...current, q: event.target.value }))} />
            <select className="form-select" value={filters.status} onChange={(event) => setFilters((current) => ({ ...current, status: event.target.value }))}>
              {FINISHED_GOODS_RECEIPT_STATUSES.map((status) => <option key={status.value} value={status.value}>{status.label}</option>)}
            </select>
          </div>
        </div>

        <div className="table-responsive">
          <table className="table master-data-table align-middle">
            <thead><tr><th>Receipt</th><th>Product</th><th>Actual</th><th>QC Result</th><th>Status</th><th className="text-end">Action</th></tr></thead>
            <tbody>
              {loading ? (
                <tr><td colSpan="6">Loading receipts...</td></tr>
              ) : receipts.length === 0 ? (
                <tr><td colSpan="6">No finished goods receipts found.</td></tr>
              ) : receipts.map((receipt) => {
                const form = { ...emptyQcForm, ...(qcForms[receipt.id] || {}) };
                return (
                  <Fragment key={receipt.id}>
                    <tr>
                      <td><strong>{receipt.receipt_number}</strong><span>{receipt.production_batch?.batch_number}</span></td>
                      <td><strong>{receipt.finished_good?.sku}</strong><span>{receipt.finished_good?.name}</span></td>
                      <td>{formatDecimal(receipt.actual_quantity)} {receipt.unit?.code}<span>Lot {receipt.lot_number || '-'}</span></td>
                      <td><strong>{formatDecimal(receipt.qc_passed_quantity)} passed</strong><span>{formatDecimal(receipt.qc_rejected_quantity)} rejected</span></td>
                      <td><span className={`status-badge ${receipt.status}`}>{formatLabel(receipt.status)}</span></td>
                      <td>
                        <div className="table-actions">
                          <button type="button" className="btn btn-sm btn-light" onClick={() => setExpandedId(expandedId === receipt.id ? null : receipt.id)}>{expandedId === receipt.id ? 'Hide' : 'Final QC'}</button>
                        </div>
                      </td>
                    </tr>
                    {expandedId === receipt.id && (
                      <tr className="expanded-row">
                        <td colSpan="6">
                          {receipt.status !== 'qc_pending' ? (
                            <div className="alert alert-light mb-0">Final QC has been completed for this receipt.</div>
                          ) : (
                            <div className="row g-3 align-items-end">
                              <div className="col-md-2"><label className="form-label">Passed Qty</label><input className="form-control" type="number" min="0" value={form.passed_quantity} onChange={(event) => updateQcForm(receipt.id, 'passed_quantity', event.target.value)} /></div>
                              <div className="col-md-2"><label className="form-label">Rejected Qty</label><input className="form-control" type="number" min="0" value={form.rejected_quantity} onChange={(event) => updateQcForm(receipt.id, 'rejected_quantity', event.target.value)} /></div>
                              <div className="col-md-3"><label className="form-label">FG Location</label><select className="form-select" value={form.location_id} onChange={(event) => updateQcForm(receipt.id, 'location_id', event.target.value)}><option value="">Select location</option>{locations.map((location) => <option key={location.id} value={location.id}>{location.full_code}</option>)}</select></div>
                              <div className="col-md-3"><label className="form-label">Notes</label><input className="form-control" value={form.notes} onChange={(event) => updateQcForm(receipt.id, 'notes', event.target.value)} /></div>
                              <div className="col-md-2"><button type="button" className="btn btn-primary w-100" disabled={actionId === `receipt-${receipt.id}`} onClick={() => applyFinalQc(receipt)}>Apply QC</button></div>
                            </div>
                          )}
                        </td>
                      </tr>
                    )}
                  </Fragment>
                );
              })}
            </tbody>
          </table>
        </div>
      </div>
    </section>
  );
}

export default FinishedGoodsReceiptPage;
