import { useEffect, useMemo, useState } from 'react';
import StatCard from '../../components/cards/StatCard.jsx';
import EmptyState from '../../components/common/EmptyState.jsx';
import StatusBadge from '../../components/common/StatusBadge.jsx';
import apiClient from '../../services/apiClient.js';
import { formatDecimal } from '../manufacturing/manufacturingConstants.js';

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

const demoMilestones = [
  'Receiving and Incoming QC are available',
  'Inventory is updated through Put Away',
  'Production Request calculates material requirements',
  'Material Issue deducts raw material stock',
  'Finished Goods Receipt and Final QC update FG inventory',
  'Delivery Order reserves and ships finished goods',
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
      tone: 'brown',
    },
    {
      label: 'Finished Goods Stock',
      value: formatDecimal(summary?.finished_goods_stock || 0),
      helper: 'QC-passed finished goods ready for delivery.',
      tone: 'green',
    },
    {
      label: 'Pending QC',
      value: summary?.pending_qc || 0,
      helper: 'Incoming QC + Final QC pending items.',
      tone: 'amber',
    },
    {
      label: 'Pending Delivery',
      value: summary?.pending_delivery_orders || 0,
      helper: 'Draft or reserved delivery orders.',
      tone: 'blue',
    },
  ], [summary]);

  return (
    <section className="page-section dashboard-page">
      <div className="dashboard-hero shadow-sm">
        <div>
          <p className="hero-eyebrow">Final MVP Portfolio</p>
          <h1>FactoryFlow WMS</h1>
          <span>
            End-to-end manufacturing-lite warehouse system for ready-to-drink coffee production,
            from supplier receiving to finished goods delivery.
          </span>
        </div>
        <div className="hero-panel">
          <strong>API Health</strong>
          <span>{healthStatus}</span>
        </div>
      </div>

      <div className="stats-grid mt-4">
        {statCards.map((card) => (
          <StatCard
            key={card.label}
            label={card.label}
            value={card.value}
            helper={card.helper}
            tone={card.tone}
          />
        ))}
      </div>

      <div className="content-card shadow-sm mt-4">
        <div className="content-card-header">
          <div>
            <p>End-to-end WMS flow</p>
            <h2>Manufacturing Warehouse Process</h2>
          </div>
          <span>Portfolio-ready MVP</span>
        </div>

        <div className="flow-list flow-list-polished">
          {productionFlows.map((flow, index) => (
            <div key={flow} className="flow-item">
              <span>{String(index + 1).padStart(2, '0')}</span>
              <strong>{flow}</strong>
            </div>
          ))}
        </div>
      </div>

      <div className="dashboard-grid mt-4">
        <div className="content-card shadow-sm">
          <div className="content-card-header">
            <div>
              <p>Demo readiness</p>
              <h2>Portfolio Walkthrough</h2>
            </div>
            <span>Demo script</span>
          </div>
          <div className="demo-checklist">
            {demoMilestones.map((item) => (
              <div className="demo-check-item" key={item}>
                <span>✓</span>
                <strong>{item}</strong>
              </div>
            ))}
          </div>
        </div>

        <div className="content-card shadow-sm">
          <div className="content-card-header">
            <div>
              <p>Operational focus</p>
              <h2>What This MVP Shows</h2>
            </div>
            <span>Full stack</span>
          </div>
          <div className="portfolio-points">
            <div><strong>Business Logic</strong><span>Inventory lifecycle, QC status, reservation, and stock movement.</span></div>
            <div><strong>Backend API</strong><span>Rails REST APIs with relational data and transactional operations.</span></div>
            <div><strong>Frontend UX</strong><span>Operational dashboard with list, form, action, and status-driven pages.</span></div>
          </div>
        </div>
      </div>

      <div className="content-card shadow-sm mt-4 master-data-list">
        <div className="content-card-header padded-header">
          <div>
            <p>Inventory audit</p>
            <h2>Recent Stock Movement</h2>
          </div>
          <span>{summary?.recent_stock_movements?.length || 0} recent movement(s)</span>
        </div>

        <div className="table-responsive">
          <table className="table master-data-table align-middle">
            <thead>
              <tr><th>Movement</th><th>Type</th><th>Item</th><th>Qty</th><th>Occurred At</th></tr>
            </thead>
            <tbody>
              {!summary?.recent_stock_movements?.length ? (
                <tr>
                  <td colSpan="5">
                    <EmptyState
                      title="No recent stock movement"
                      description="Stock movement will appear after put away, material issue, final QC, or delivery actions."
                    />
                  </td>
                </tr>
              ) : summary.recent_stock_movements.map((movement) => (
                <tr key={movement.id}>
                  <td><strong>{movement.movement_number}</strong></td>
                  <td><StatusBadge status={movement.movement_type} /></td>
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
