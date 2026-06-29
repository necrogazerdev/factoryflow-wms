import { formatLabel } from '../../domains/manufacturing/manufacturingConstants.js';

function StatusBadge({ status }) {
  if (!status) return <span className="status-badge">-</span>;

  return (
    <span className={`status-badge ${status}`}>
      {formatLabel(status)}
    </span>
  );
}

export default StatusBadge;
