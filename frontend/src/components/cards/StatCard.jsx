const toneIcons = {
  amber: '◒',
  blue: '◆',
  brown: '▰',
  default: '▣',
  green: '✓',
  purple: '✦',
};

function StatCard({ label, value, helper, tone = 'default' }) {
  return (
    <div className={`stat-card shadow-sm stat-card-${tone}`}>
      <div className="stat-card-topline">
        <span>{label}</span>
        <i aria-hidden="true">{toneIcons[tone] || toneIcons.default}</i>
      </div>
      <strong>{value}</strong>
      <small>{helper}</small>
    </div>
  );
}

export default StatCard;
