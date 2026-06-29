import { useCallback, useEffect, useMemo, useState } from 'react';
import inventoryApi from '../../services/inventoryApi.js';
import masterDataApi from '../../services/masterDataApi.js';
import { formatDecimal, formatLabel } from '../inventory/inventoryConstants.js';

function PutAwayPage() {
  const [queue, setQueue] = useState([]);
  const [locations, setLocations] = useState([]);
  const [forms, setForms] = useState({});
  const [loading, setLoading] = useState(false);
  const [submittingId, setSubmittingId] = useState(null);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');

  const fetchData = useCallback(async () => {
    setLoading(true);
    setError('');

    try {
      const [queueData, locationData] = await Promise.all([
        inventoryApi.putAwayQueue(),
        masterDataApi.list('locations', { status: 'active' }),
      ]);
      setQueue(queueData);
      setLocations(locationData);

      const nextForms = {};
      queueData.forEach((item) => {
        nextForms[item.id] = {
          location_id: item.destination_location_id || '',
          quantity: item.remaining_put_away_quantity || item.accepted_quantity || '',
          notes: '',
        };
      });
      setForms(nextForms);
    } catch (fetchError) {
      setError(fetchError.response?.data?.error || 'Failed to load put away queue.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    fetchData();
  }, [fetchData]);

  const stats = useMemo(() => {
    const totalRemaining = queue.reduce((sum, item) => sum + Number(item.remaining_put_away_quantity || 0), 0);
    const uniqueReceivings = new Set(queue.map((item) => item.receiving_id)).size;

    return {
      queueCount: queue.length,
      totalRemaining,
      uniqueReceivings,
    };
  }, [queue]);

  const updateForm = (itemId, key, value) => {
    setForms((current) => ({
      ...current,
      [itemId]: {
        ...(current[itemId] || {}),
        [key]: value,
      },
    }));
  };

  const handlePutAway = async (item) => {
    const payload = forms[item.id] || {};
    if (!payload.location_id || !payload.quantity) {
      setError('Destination location and quantity are required.');
      return;
    }

    setSubmittingId(item.id);
    setError('');
    setSuccess('');

    try {
      await inventoryApi.putAway(item.id, payload);
      setSuccess(`${item.item?.sku} successfully put away.`);
      await fetchData();
    } catch (submitError) {
      setError(submitError.response?.data?.errors?.join(', ') || submitError.response?.data?.error || 'Failed to put away item.');
    } finally {
      setSubmittingId(null);
    }
  };

  return (
    <section className="page-section operation-page">
      <div className="page-heading master-data-heading">
        <div>
          <p>Warehouse Operation</p>
          <h1>Put Away Queue</h1>
          <span>Move QC-passed raw materials and packaging materials into warehouse locations to create available stock.</span>
        </div>
        <button type="button" className="btn btn-outline-secondary" onClick={fetchData} disabled={loading}>
          Refresh
        </button>
      </div>

      <div className="stats-grid receiving-summary-grid">
        <div className="stat-card shadow-sm">
          <span>Queue Items</span>
          <strong>{stats.queueCount}</strong>
          <small>QC-passed receiving items waiting location assignment.</small>
        </div>
        <div className="stat-card shadow-sm">
          <span>Remaining Qty</span>
          <strong>{formatDecimal(stats.totalRemaining)}</strong>
          <small>Total accepted quantity that still needs put away.</small>
        </div>
        <div className="stat-card shadow-sm">
          <span>Receivings</span>
          <strong>{stats.uniqueReceivings}</strong>
          <small>Source receiving documents in queue.</small>
        </div>
        <div className="stat-card shadow-sm">
          <span>Locations</span>
          <strong>{locations.length}</strong>
          <small>Active destination locations available.</small>
        </div>
      </div>

      {error && <div className="alert alert-danger">{error}</div>}
      {success && <div className="alert alert-success">{success}</div>}

      <div className="content-card shadow-sm master-data-list">
        <div className="master-data-toolbar">
          <div>
            <strong>{queue.length} items pending put away</strong>
            <span>Choose destination location and quantity, then confirm put away.</span>
          </div>
        </div>

        <div className="table-responsive">
          <table className="table master-data-table align-middle">
            <thead>
              <tr>
                <th>Receiving</th>
                <th>Item</th>
                <th>Lot / Expiry</th>
                <th>QC Status</th>
                <th>Accepted</th>
                <th>Put Away</th>
                <th>Remaining</th>
                <th>Destination</th>
                <th>Qty</th>
                <th className="text-end">Action</th>
              </tr>
            </thead>
            <tbody>
              {loading ? (
                <tr>
                  <td colSpan="10">Loading put away queue...</td>
                </tr>
              ) : queue.length === 0 ? (
                <tr>
                  <td colSpan="10">No items waiting for put away.</td>
                </tr>
              ) : (
                queue.map((item) => (
                  <tr key={item.id}>
                    <td>
                      <strong>{item.receiving?.receiving_number}</strong>
                      <span>{item.receiving?.supplier?.name || '-'}</span>
                    </td>
                    <td>
                      <strong>{item.item?.sku}</strong>
                      <span>{item.item?.name}</span>
                    </td>
                    <td>
                      <strong>{item.lot_number || '-'}</strong>
                      <span>{item.expiry_date || 'No expiry'}</span>
                    </td>
                    <td><span className={`status-badge ${item.qc_status}`}>{formatLabel(item.qc_status)}</span></td>
                    <td>{formatDecimal(item.accepted_quantity)} {item.unit?.code}</td>
                    <td>{formatDecimal(item.put_away_quantity)} {item.unit?.code}</td>
                    <td><strong>{formatDecimal(item.remaining_put_away_quantity)} {item.unit?.code}</strong></td>
                    <td>
                      <select
                        className="form-select form-select-sm"
                        value={forms[item.id]?.location_id || ''}
                        onChange={(event) => updateForm(item.id, 'location_id', event.target.value)}
                      >
                        <option value="">Select location</option>
                        {locations.map((location) => (
                          <option key={location.id} value={location.id}>
                            {location.full_code || `${location.warehouse?.code}-${location.code}`}
                          </option>
                        ))}
                      </select>
                    </td>
                    <td>
                      <input
                        type="number"
                        min="0"
                        step="0.001"
                        className="form-control form-control-sm"
                        value={forms[item.id]?.quantity || ''}
                        onChange={(event) => updateForm(item.id, 'quantity', event.target.value)}
                      />
                    </td>
                    <td className="text-end">
                      <button
                        type="button"
                        className="btn btn-sm btn-primary"
                        disabled={submittingId === item.id}
                        onClick={() => handlePutAway(item)}
                      >
                        {submittingId === item.id ? 'Saving...' : 'Put Away'}
                      </button>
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

export default PutAwayPage;
