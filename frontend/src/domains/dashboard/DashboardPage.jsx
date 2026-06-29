import { useEffect, useState } from 'react';
import StatCard from '../../components/cards/StatCard.jsx';
import apiClient from '../../services/apiClient.js';

const statCards = [
  {
    label: 'Raw Material Stock',
    value: '128 items',
    helper: 'Available across raw material warehouse',
  },
  {
    label: 'Pending Incoming QC',
    value: '12 lots',
    helper: 'Waiting supplier material inspection',
  },
  {
    label: 'Active Production',
    value: '4 batches',
    helper: 'Currently in WIP / production batch',
  },
  {
    label: 'Finished Goods',
    value: '2,840 bottles',
    helper: 'Ready for delivery after final QC',
  },
];

const productionFlows = [
  'Raw Material Receiving',
  'Incoming QC',
  'Put Away',
  'Production Request',
  'Material Issue',
  'Production Batch',
  'Finished Goods Receipt',
  'Final QC',
  'Delivery Order',
];

function DashboardPage() {
  const [healthStatus, setHealthStatus] = useState('Checking API connection...');

  useEffect(() => {
    let isMounted = true;

    apiClient
      .get('/api/v1/health')
      .then((response) => {
        if (!isMounted) return;
        setHealthStatus(response.data?.message || 'Backend connected');
      })
      .catch(() => {
        if (!isMounted) return;
        setHealthStatus('Backend not connected yet. Run Rails API on port 3000.');
      });

    return () => {
      isMounted = false;
    };
  }, []);

  return (
    <section className="page-section">
      <div className="page-heading">
        <p>Overview</p>
        <h1>FactoryFlow Dashboard</h1>
        <span>
          Monitor supplier receiving, raw material QC, production batches,
          finished goods, and delivery readiness.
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
            <p>Manufacturing-lite flow</p>
            <h2>Core Warehouse Process</h2>
          </div>
          <span>Phase 1 preview</span>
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
    </section>
  );
}

export default DashboardPage;
