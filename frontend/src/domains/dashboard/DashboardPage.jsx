import { useEffect, useMemo, useState } from 'react';
import StatCard from '../../components/cards/StatCard.jsx';
import apiClient from '../../services/apiClient.js';
import { formatDecimal, formatLabel } from '../manufacturing/manufacturingConstants.js';

const productionFlows = [
  'Raw Material Receiving',
  'Incoming QC',
  'Put Away',
  'Raw Material Inventory',
  'Recipe / BOM',
  'Production Request',
  'Material Issue',
  'Production Batch',
  'Finished Goods Receipt',
  'Final QC',
  'Finished Goods Inventory',
  'Delivery Order',
];

function DashboardPage() {
  const [healthStatus, setHealthStatus] = useState('Checking API connection...');
  const [summary, setSummary] = useState(null);

  useEffect(() => {
    let isMounted = true;

    Promise.all([
      apiClient.get('/api/v1/health'),
      apiClient.get('/api/v1/dashboard/summary'),
    ])
      .then(([healthResponse, summaryResponse]) => {
        if (!isMounted) return;
        setHealthStatus(healthResponse.data?.message || 'Backend connected');
        setSummary(summaryResponse.data?.data || null);
      })
      .catch(() => {
        if (!isMounted) return;
        setHealthStatus('Backend not connected yet. Run Rails API on port 3000.');
      });

    return () => {
      isMounted = false;
    };
  }, []);

  const statCards = useMemo(() => [
    {
      label: 'Raw Material Stock',
      value: formatDecimal(summary?.raw_material_stock || 0),
      helper: 'Available raw and packaging material stock.',
    },
    {
      label: 'Finished Goods Stock',
      value: formatDecimal(summary?.finished_goods_stock || 0),
      helper: 'QC-passed finished goods ready for delivery.',
    },
    {
      label: 'Pending QC',
      value: summary?.pending_qc || 0,
      helper: 'Incoming QC + Final QC pending items.',
    },
    {
      label: 'Pending Delivery',
      value: summary?.pending_delivery_orders || 0,
      helper: 'Draft or reserved delivery orders.',
    },
  ], [summary]);

  return (
    <section className="page-section">
      <div className="page-heading">
        <p>Overview</p>
        <h1>FactoryFlow Dashboard</h1>
        <span>
          Monitor receiving, QC, inventory, production batches, finished goods,
          stock movement, and delivery readiness.
        </span>
      </div>

      <div className="health-banner">
        <strong>API Health:</strong> {healthStatus}
      </div>

      <div className="stats-grid">
        {statCards.map((card) => (
          <StatCard
            key={card.label}
            label={card.label}
            value={card.value}
            helper={card.helper}
          />
        ))}
      </div>

      <div className="content-card shadow-sm mt-4">
        <div className="content-card-header">
          <div>
            <p>End-to-end WMS flow</p>
            <h2>Manufacturing Warehouse Process</h2>
          </div>
          <span>Final MVP Super Sprint</span>
        </div>

        <div className="flow-list">
          {productionFlows.map((flow, index) => (
            <div key={flow} className="flow-item">
              <span>{String(index + 1).padStart(2, '0')}</span>
              <strong>{flow}</strong>
            </div>
          ))}
        </div>
      </div>

      <div className="content-card shadow-sm mt-4 master-data-list">
        <div className="content-card-header">
          <div>
            <p>Inventory audit</p>
            <h2>Recent Stock Movement</h2>
          </div>
          <span>{summary?.recent_stock_movements?.length || 0} recent movement(s)</span>
        </div>

        <div className="table-responsive">
          <table className="table master-data-table align-middle">
            <thead><tr><th>Movement</th><th>Type</th><th>Item</th><th>Qty</th><th>Occurred At</th></tr></thead>
            <tbody>
              {!summary?.recent_stock_movements?.length ? (
                <tr><td colSpan="5">No recent stock movement found.</td></tr>
              ) : summary.recent_stock_movements.map((movement) => (
                <tr key={movement.id}>
                  <td><strong>{movement.movement_number}</strong></td>
                  <td><span className={`status-badge ${movement.movement_type}`}>{formatLabel(movement.movement_type)}</span></td>
                  <td><strong>{movement.item?.sku}</strong><span>{movement.item?.name}</span></td>
                  <td>{formatDecimal(movement.quantity)} {movement.unit?.code}</td>
                  <td>{movement.occurred_at ? new Date(movement.occurred_at).toLocaleString() : '-'}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </section>
  );
}

export default DashboardPage;
