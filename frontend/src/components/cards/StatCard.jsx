function StatCard({ label, value, helper, tone = 'default' }) {
  return (
    <div className={`stat-card shadow-sm stat-card-${tone}`}>
      <span>{label}</span>
      <strong>{value}</strong>
      <small>{helper}</small>
    </div>
  );
}

export default StatCard;
