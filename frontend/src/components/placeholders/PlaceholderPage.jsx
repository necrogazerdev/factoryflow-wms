function PlaceholderPage({ title }) {
  return (
    <section className="page-section">
      <div className="page-heading">
        <p>Phase 1 Foundation</p>
        <h1>{title}</h1>
        <span>
          This module is prepared for the next sprint. The route and layout are
          ready, but business logic will be implemented in later phases.
        </span>
      </div>
    </section>
  );
}

export default PlaceholderPage;
