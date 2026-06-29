function EmptyState({ title = 'No data found', description = 'There is no data to display yet.' }) {
  return (
    <div className="empty-state">
      <div className="empty-state-icon">∅</div>
      <strong>{title}</strong>
      <span>{description}</span>
    </div>
  );
}

export default EmptyState;
