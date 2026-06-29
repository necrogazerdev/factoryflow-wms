import { Fragment, useCallback, useEffect, useMemo, useState } from 'react';
import manufacturingApi from '../../services/manufacturingApi.js';
import { MATERIAL_ISSUE_STATUSES, formatDecimal, formatLabel } from '../manufacturing/manufacturingConstants.js';

function MaterialIssuePage() {
  const [queue, setQueue] = useState([]);
  const [issues, setIssues] = useState([]);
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
      const [queueData, issueData] = await Promise.all([
        manufacturingApi.materialIssueQueue(),
        manufacturingApi.materialIssues(filters),
      ]);
      setQueue(queueData);
      setIssues(issueData);
    } catch (fetchError) {
      setError(fetchError.response?.data?.error || 'Failed to load material issue data.');
    } finally {
      setLoading(false);
    }
  }, [filters]);

  useEffect(() => {
    fetchData();
  }, [fetchData]);

  const stats = useMemo(() => ({
    queue: queue.length,
    draft: issues.filter((issue) => issue.status === 'draft').length,
    issued: issues.filter((issue) => issue.status === 'issued').length,
    cancelled: issues.filter((issue) => issue.status === 'cancelled').length,
  }), [queue, issues]);

  const createIssue = async (request) => {
    setActionId(`queue-${request.id}`);
    setError('');
    setSuccess('');

    try {
      const issue = await manufacturingApi.createMaterialIssue({
        production_request_id: request.id,
        notes: `Material issue generated from ${request.request_number}`,
      });
      setSuccess(`${issue.issue_number} prepared from ${request.request_number}. Review items, then issue materials.`);
      setExpandedId(issue.id);
      await fetchData();
    } catch (createError) {
      setError(createError.response?.data?.errors?.join(', ') || createError.response?.data?.error || 'Failed to prepare material issue.');
    } finally {
      setActionId(null);
    }
  };

  const runIssueAction = async (issue, action) => {
    setActionId(issue.id);
    setError('');
    setSuccess('');

    try {
      if (action === 'issue') {
        const result = await manufacturingApi.issueMaterialIssue(issue.id);
        setSuccess(`${result.data?.issue_number || issue.issue_number} issued. Production batch ${result.production_batch?.batch_number || ''} created.`);
      } else {
        await manufacturingApi.cancelMaterialIssue(issue.id);
        setSuccess(`${issue.issue_number} cancelled.`);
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
          <h1>Material Issue</h1>
          <span>Issue approved production request materials from raw material inventory into WIP / production batch.</span>
        </div>
        <button type="button" className="btn btn-outline-secondary" onClick={fetchData} disabled={loading}>Refresh</button>
      </div>

      <div className="stats-grid receiving-summary-grid">
        <div className="stat-card shadow-sm"><span>Issue Queue</span><strong>{stats.queue}</strong><small>Approved production requests waiting for material issue.</small></div>
        <div className="stat-card shadow-sm"><span>Draft Issues</span><strong>{stats.draft}</strong><small>Prepared but not issued yet.</small></div>
        <div className="stat-card shadow-sm"><span>Issued</span><strong>{stats.issued}</strong><small>Materials deducted and batch created.</small></div>
        <div className="stat-card shadow-sm"><span>Cancelled</span><strong>{stats.cancelled}</strong><small>Cancelled material issues.</small></div>
      </div>

      {error && <div className="alert alert-danger">{error}</div>}
      {success && <div className="alert alert-success">{success}</div>}

      <div className="content-card shadow-sm master-data-list">
        <div className="master-data-toolbar">
          <div>
            <strong>{queue.length} approved request(s)</strong>
            <span>Prepare a material issue from an approved production request.</span>
          </div>
        </div>

        <div className="table-responsive">
          <table className="table master-data-table align-middle">
            <thead><tr><th>Request</th><th>Product</th><th>Target</th><th>Status</th><th className="text-end">Action</th></tr></thead>
            <tbody>
              {loading ? (
                <tr><td colSpan="5">Loading issue queue...</td></tr>
              ) : queue.length === 0 ? (
                <tr><td colSpan="5">No approved production request waiting for material issue.</td></tr>
              ) : queue.map((request) => (
                <tr key={request.id}>
                  <td><strong>{request.request_number}</strong><span>Planned {request.planned_start_date || '-'}</span></td>
                  <td><strong>{request.finished_good?.sku}</strong><span>{request.finished_good?.name}</span></td>
                  <td>{formatDecimal(request.target_quantity)} {request.finished_good?.unit?.code}</td>
                  <td><span className={`status-badge ${request.status}`}>{formatLabel(request.status)}</span></td>
                  <td>
                    <div className="table-actions">
                      <button type="button" className="btn btn-sm btn-primary" disabled={actionId === `queue-${request.id}`} onClick={() => createIssue(request)}>
                        {actionId === `queue-${request.id}` ? 'Preparing...' : 'Prepare Issue'}
                      </button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>

      <div className="content-card shadow-sm master-data-list mt-4">
        <div className="master-data-toolbar">
          <div>
            <strong>{issues.length} material issue(s)</strong>
            <span>Review issued materials and production batch handoff.</span>
          </div>
          <div className="master-data-filters">
            <input className="form-control" placeholder="Search issue/request/product..." value={filters.q} onChange={(event) => setFilters((current) => ({ ...current, q: event.target.value }))} />
            <select className="form-select" value={filters.status} onChange={(event) => setFilters((current) => ({ ...current, status: event.target.value }))}>
              {MATERIAL_ISSUE_STATUSES.map((status) => <option key={status.value} value={status.value}>{status.label}</option>)}
            </select>
          </div>
        </div>

        <div className="table-responsive">
          <table className="table master-data-table align-middle">
            <thead>
              <tr>
                <th>Issue</th>
                <th>Production Request</th>
                <th>Product</th>
                <th>Items</th>
                <th>Status</th>
                <th className="text-end">Action</th>
              </tr>
            </thead>
            <tbody>
              {loading ? (
                <tr><td colSpan="6">Loading material issues...</td></tr>
              ) : issues.length === 0 ? (
                <tr><td colSpan="6">No material issues found.</td></tr>
              ) : issues.map((issue) => (
                <Fragment key={issue.id}>
                  <tr>
                    <td><strong>{issue.issue_number}</strong><span>{issue.issued_at ? `Issued ${issue.issued_at}` : 'Not issued yet'}</span></td>
                    <td><strong>{issue.production_request?.request_number}</strong><span>{issue.production_request?.status && formatLabel(issue.production_request.status)}</span></td>
                    <td><strong>{issue.production_request?.finished_good?.sku}</strong><span>{issue.production_request?.finished_good?.name}</span></td>
                    <td>{issue.items?.length || 0} item rows</td>
                    <td><span className={`status-badge ${issue.status}`}>{formatLabel(issue.status)}</span></td>
                    <td>
                      <div className="table-actions">
                        <button type="button" className="btn btn-sm btn-light" onClick={() => setExpandedId(expandedId === issue.id ? null : issue.id)}>{expandedId === issue.id ? 'Hide' : 'Detail'}</button>
                        <button type="button" className="btn btn-sm btn-primary" disabled={actionId === issue.id || issue.status !== 'draft'} onClick={() => runIssueAction(issue, 'issue')}>Issue</button>
                        <button type="button" className="btn btn-sm btn-outline-danger" disabled={actionId === issue.id || issue.status !== 'draft'} onClick={() => runIssueAction(issue, 'cancel')}>Cancel</button>
                      </div>
                    </td>
                  </tr>
                  {expandedId === issue.id && (
                    <tr className="expanded-row">
                      <td colSpan="6">
                        <div className="table-responsive">
                          <table className="table table-sm mb-0">
                            <thead><tr><th>Material</th><th>Issue Qty</th><th>Lot / Expiry</th><th>Source Location</th><th>Status</th></tr></thead>
                            <tbody>
                              {issue.items?.map((item) => (
                                <tr key={item.id}>
                                  <td><strong>{item.item?.sku}</strong><span>{item.item?.name}</span></td>
                                  <td>{formatDecimal(item.issue_quantity)} {item.unit?.code}</td>
                                  <td><strong>{item.lot_number || '-'}</strong><span>{item.expiry_date || '-'}</span></td>
                                  <td>{item.source_location?.full_code || '-'}</td>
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

export default MaterialIssuePage;
