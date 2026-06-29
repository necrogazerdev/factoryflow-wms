import { Fragment, useCallback, useEffect, useMemo, useState } from 'react';
import manufacturingApi from '../../services/manufacturingApi.js';
import { PRODUCTION_STATUSES, formatDecimal, formatLabel } from './manufacturingConstants.js';

const emptyForm = {
  recipe_id: '',
  target_quantity: '',
  requested_date: new Date().toISOString().slice(0, 10),
  planned_start_date: '',
  notes: '',
};

function ProductionRequestsPage() {
  const [recipes, setRecipes] = useState([]);
  const [requests, setRequests] = useState([]);
  const [filters, setFilters] = useState({ q: '', status: '' });
  const [form, setForm] = useState(emptyForm);
  const [expandedId, setExpandedId] = useState(null);
  const [loading, setLoading] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [actionId, setActionId] = useState(null);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');

  const fetchData = useCallback(async () => {
    setLoading(true);
    setError('');

    try {
      const [recipeData, requestData] = await Promise.all([
        manufacturingApi.recipes({ status: 'active' }),
        manufacturingApi.productionRequests(filters),
      ]);
      setRecipes(recipeData);
      setRequests(requestData);
    } catch (fetchError) {
      setError(fetchError.response?.data?.error || 'Failed to load production requests.');
    } finally {
      setLoading(false);
    }
  }, [filters]);

  useEffect(() => {
    fetchData();
  }, [fetchData]);

  const selectedRecipe = recipes.find((recipe) => String(recipe.id) === String(form.recipe_id));

  const previewMaterials = useMemo(() => {
    if (!selectedRecipe || !Number(form.target_quantity)) return [];
    const multiplier = Number(form.target_quantity) / Number(selectedRecipe.output_quantity || 1);
    return (selectedRecipe.materials || []).map((material) => ({
      ...material,
      required_quantity: Number(material.quantity || 0) * multiplier,
    }));
  }, [selectedRecipe, form.target_quantity]);

  const stats = useMemo(() => ({
    total: requests.length,
    ready: requests.filter((request) => request.status === 'ready').length,
    waiting: requests.filter((request) => request.status === 'waiting_material').length,
    approved: requests.filter((request) => request.status === 'approved').length,
  }), [requests]);

  const updateForm = (key, value) => {
    setForm((current) => ({ ...current, [key]: value }));
  };

  const handleSubmit = async (event) => {
    event.preventDefault();
    setSubmitting(true);
    setError('');
    setSuccess('');

    try {
      await manufacturingApi.createProductionRequest(form);
      setSuccess('Production request created and material availability calculated.');
      setForm(emptyForm);
      await fetchData();
    } catch (submitError) {
      setError(submitError.response?.data?.errors?.join(', ') || submitError.response?.data?.error || 'Failed to create production request.');
    } finally {
      setSubmitting(false);
    }
  };

  const runAction = async (request, action) => {
    setActionId(request.id);
    setError('');
    setSuccess('');

    try {
      if (action === 'approve') {
        await manufacturingApi.approveProductionRequest(request.id);
        setSuccess(`${request.request_number} approved.`);
      } else if (action === 'cancel') {
        await manufacturingApi.cancelProductionRequest(request.id);
        setSuccess(`${request.request_number} cancelled.`);
      } else {
        await manufacturingApi.recalculateProductionRequest(request.id);
        setSuccess(`${request.request_number} recalculated.`);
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
          <h1>Production Requests</h1>
          <span>Create production requests from Recipe/BOM and check material availability before approval.</span>
        </div>
        <button type="button" className="btn btn-outline-secondary" onClick={fetchData} disabled={loading}>Refresh</button>
      </div>

      <div className="stats-grid receiving-summary-grid">
        <div className="stat-card shadow-sm"><span>Total Requests</span><strong>{stats.total}</strong><small>Production requests in this view.</small></div>
        <div className="stat-card shadow-sm"><span>Ready</span><strong>{stats.ready}</strong><small>All materials are available.</small></div>
        <div className="stat-card shadow-sm"><span>Waiting Material</span><strong>{stats.waiting}</strong><small>Requests with shortage.</small></div>
        <div className="stat-card shadow-sm"><span>Approved</span><strong>{stats.approved}</strong><small>Ready for material issue phase.</small></div>
      </div>

      {error && <div className="alert alert-danger">{error}</div>}
      {success && <div className="alert alert-success">{success}</div>}

      <form className="content-card shadow-sm master-data-form" onSubmit={handleSubmit}>
        <div className="master-data-form-header">
          <div>
            <h2>Create Production Request</h2>
            <p>Select a recipe and target quantity. The system will calculate required materials and shortage automatically.</p>
          </div>
        </div>

        <div className="form-grid">
          <label>
            Recipe / Finished Good
            <select className="form-select" value={form.recipe_id} onChange={(event) => updateForm('recipe_id', event.target.value)} required>
              <option value="">Select recipe</option>
              {recipes.map((recipe) => (
                <option key={recipe.id} value={recipe.id}>{recipe.finished_good?.sku} - {recipe.name}</option>
              ))}
            </select>
          </label>
          <label>
            Target Quantity
            <input type="number" min="0" step="0.001" className="form-control" value={form.target_quantity} onChange={(event) => updateForm('target_quantity', event.target.value)} required />
            <small>{selectedRecipe?.finished_good?.unit?.code || 'bottle'}</small>
          </label>
          <label>
            Requested Date
            <input type="date" className="form-control" value={form.requested_date} onChange={(event) => updateForm('requested_date', event.target.value)} required />
          </label>
          <label>
            Planned Start
            <input type="date" className="form-control" value={form.planned_start_date} onChange={(event) => updateForm('planned_start_date', event.target.value)} />
          </label>
        </div>

        <label className="form-full mt-3">
          Notes
          <textarea className="form-control" rows="2" value={form.notes} onChange={(event) => updateForm('notes', event.target.value)} />
        </label>

        {previewMaterials.length > 0 && (
          <div className="material-preview mt-3">
            <strong>Material Requirement Preview</strong>
            <div className="table-responsive mt-2">
              <table className="table master-data-table align-middle">
                <thead><tr><th>Material</th><th>Role</th><th>Required</th></tr></thead>
                <tbody>
                  {previewMaterials.map((material) => (
                    <tr key={material.id}>
                      <td><strong>{material.material_item?.sku}</strong><span>{material.material_item?.name}</span></td>
                      <td>{formatLabel(material.material_role)}</td>
                      <td>{formatDecimal(material.required_quantity)} {material.unit?.code}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        )}

        <div className="form-actions">
          <button type="button" className="btn btn-light" onClick={() => setForm(emptyForm)}>Reset</button>
          <button type="submit" className="btn btn-primary" disabled={submitting}>{submitting ? 'Creating...' : 'Create Request'}</button>
        </div>
      </form>

      <div className="content-card shadow-sm master-data-list mt-4">
        <div className="master-data-toolbar">
          <div>
            <strong>{requests.length} production requests</strong>
            <span>Review material availability and approve requests that are ready.</span>
          </div>
          <div className="master-data-filters">
            <input className="form-control" placeholder="Search request/product..." value={filters.q} onChange={(event) => setFilters((current) => ({ ...current, q: event.target.value }))} />
            <select className="form-select" value={filters.status} onChange={(event) => setFilters((current) => ({ ...current, status: event.target.value }))}>
              {PRODUCTION_STATUSES.map((status) => <option key={status.value} value={status.value}>{status.label}</option>)}
            </select>
          </div>
        </div>

        <div className="table-responsive">
          <table className="table master-data-table align-middle">
            <thead>
              <tr>
                <th>Request</th>
                <th>Product</th>
                <th>Target</th>
                <th>Material Status</th>
                <th>Status</th>
                <th className="text-end">Action</th>
              </tr>
            </thead>
            <tbody>
              {loading ? (
                <tr><td colSpan="6">Loading production requests...</td></tr>
              ) : requests.length === 0 ? (
                <tr><td colSpan="6">No production requests found.</td></tr>
              ) : requests.map((request) => (
                <Fragment key={request.id}>
                  <tr>
                    <td><strong>{request.request_number}</strong><span>Requested {request.requested_date}</span></td>
                    <td><strong>{request.finished_good?.sku}</strong><span>{request.finished_good?.name}</span></td>
                    <td>{formatDecimal(request.target_quantity)} {request.finished_good?.unit?.code}</td>
                    <td>
                      <strong>{request.total_materials} materials</strong>
                      <span>{request.total_shortage_items > 0 ? `${request.total_shortage_items} shortage item(s)` : 'All materials available'}</span>
                    </td>
                    <td><span className={`status-badge ${request.status}`}>{formatLabel(request.status)}</span></td>
                    <td>
                      <div className="table-actions">
                        <button type="button" className="btn btn-sm btn-light" onClick={() => setExpandedId(expandedId === request.id ? null : request.id)}>{expandedId === request.id ? 'Hide' : 'Detail'}</button>
                        <button type="button" className="btn btn-sm btn-outline-secondary" disabled={actionId === request.id} onClick={() => runAction(request, 'recalculate')}>Recalc</button>
                        <button type="button" className="btn btn-sm btn-primary" disabled={actionId === request.id || request.status !== 'ready'} onClick={() => runAction(request, 'approve')}>Approve</button>
                        <button type="button" className="btn btn-sm btn-outline-danger" disabled={actionId === request.id || request.status === 'cancelled'} onClick={() => runAction(request, 'cancel')}>Cancel</button>
                      </div>
                    </td>
                  </tr>
                  {expandedId === request.id && (
                    <tr key={`${request.id}-materials`} className="expanded-row">
                      <td colSpan="6">
                        <div className="table-responsive">
                          <table className="table table-sm mb-0">
                            <thead><tr><th>Material</th><th>Required</th><th>Available</th><th>Shortage</th><th>Status</th></tr></thead>
                            <tbody>
                              {request.materials?.map((material) => (
                                <tr key={material.id}>
                                  <td><strong>{material.item?.sku}</strong><span>{material.item?.name}</span></td>
                                  <td>{formatDecimal(material.required_quantity)} {material.unit?.code}</td>
                                  <td>{formatDecimal(material.available_quantity)} {material.unit?.code}</td>
                                  <td>{formatDecimal(material.shortage_quantity)} {material.unit?.code}</td>
                                  <td><span className={`status-badge ${material.status}`}>{formatLabel(material.status)}</span></td>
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

export default ProductionRequestsPage;
