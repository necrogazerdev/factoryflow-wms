function StatCard({ label, value, helper }) {
  return (
    <div className="stat-card shadow-sm">
      <span>{label}</span>
      <strong>{value}</strong>
      <small>{helper}</small>
    </div>
  );
}

export default StatCard;
