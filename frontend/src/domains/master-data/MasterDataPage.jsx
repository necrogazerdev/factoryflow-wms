import { useCallback, useEffect, useMemo, useState } from 'react';
import masterDataApi from '../../services/masterDataApi.js';
import { STATUS_OPTIONS } from './masterDataConstants.js';

const getColumnValue = (row, column) => {
  if (typeof column.accessor === 'function') {
    return column.accessor(row);
  }

  return row[column.accessor];
};

const buildInitialForm = (fields) =>
  fields.reduce((form, field) => {
    form[field.name] = field.defaultValue ?? (field.type === 'checkbox' ? false : '');
    return form;
  }, {});

function MasterDataPage({
  title,
  eyebrow = 'Master Data',
  description,
  resource,
  payloadKey,
  columns,
  fields,
  filters,
}) {
  const initialForm = useMemo(() => buildInitialForm(fields), [fields]);
  const [rows, setRows] = useState([]);
  const [form, setForm] = useState(initialForm);
  const [editingRow, setEditingRow] = useState(null);
  const [showForm, setShowForm] = useState(false);
  const [search, setSearch] = useState('');
  const [status, setStatus] = useState('');
  const [extraFilters, setExtraFilters] = useState({});
  const [loading, setLoading] = useState(false);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');

  const fetchRows = useCallback(async () => {
    setLoading(true);
    setError('');

    try {
      const data = await masterDataApi.list(resource, {
        q: search || undefined,
        status: status || undefined,
        ...extraFilters,
      });
      setRows(data);
    } catch (fetchError) {
      setError(
        fetchError.response?.data?.error ||
          fetchError.response?.data?.errors?.join(', ') ||
          'Failed to load master data.',
      );
    } finally {
      setLoading(false);
    }
  }, [extraFilters, resource, search, status]);

  useEffect(() => {
    fetchRows();
  }, [fetchRows]);

  useEffect(() => {
    setForm(initialForm);
  }, [initialForm]);

  const resetForm = () => {
    setEditingRow(null);
    setForm(initialForm);
    setShowForm(false);
    setError('');
  };

  const handleChange = (event) => {
    const { name, type, value, checked } = event.target;
    setForm((currentForm) => ({
      ...currentForm,
      [name]: type === 'checkbox' ? checked : value,
    }));
  };

  const handleSubmit = async (event) => {
    event.preventDefault();
    setSaving(true);
    setError('');

    try {
      if (editingRow) {
        await masterDataApi.update(resource, payloadKey, editingRow.id, form);
      } else {
        await masterDataApi.create(resource, payloadKey, form);
      }

      resetForm();
      await fetchRows();
    } catch (submitError) {
      setError(
        submitError.response?.data?.errors?.join(', ') ||
          submitError.response?.data?.error ||
          'Failed to save master data.',
      );
    } finally {
      setSaving(false);
    }
  };

  const handleEdit = (row) => {
    const nextForm = fields.reduce((currentForm, field) => {
      currentForm[field.name] = row[field.name] ?? field.defaultValue ?? '';
      return currentForm;
    }, {});

    setEditingRow(row);
    setForm(nextForm);
    setShowForm(true);
    setError('');
  };

  const handleDelete = async (row) => {
    const confirmed = window.confirm(`Delete ${row.name || row.code || row.sku}?`);

    if (!confirmed) return;

    setLoading(true);
    setError('');

    try {
      await masterDataApi.remove(resource, row.id);
      await fetchRows();
    } catch (deleteError) {
      setError(
        deleteError.response?.data?.errors?.join(', ') ||
          deleteError.response?.data?.error ||
          'Failed to delete record.',
      );
    } finally {
      setLoading(false);
    }
  };

  const handleExtraFilterChange = (event) => {
    const { name, value } = event.target;
    setExtraFilters((currentFilters) => ({
      ...currentFilters,
      [name]: value || undefined,
    }));
  };

  return (
    <section className="page-section master-data-page">
      <div className="page-heading master-data-heading">
        <div>
          <p>{eyebrow}</p>
          <h1>{title}</h1>
          <span>{description}</span>
        </div>
        <button
          type="button"
          className="btn btn-primary"
          onClick={() => {
            setShowForm((currentValue) => !currentValue);
            setEditingRow(null);
            setForm(initialForm);
          }}
        >
          {showForm ? 'Close Form' : `Add ${title}`}
        </button>
      </div>

      {showForm && (
        <form className="content-card shadow-sm master-data-form" onSubmit={handleSubmit}>
          <div className="content-card-header">
            <div>
              <p>{editingRow ? 'Update record' : 'Create record'}</p>
              <h2>{editingRow ? `Edit ${title}` : `New ${title}`}</h2>
            </div>
            {editingRow && <span>Editing #{editingRow.id}</span>}
          </div>

          <div className="form-grid">
            {fields.map((field) => (
              <div key={field.name} className={field.fullWidth ? 'form-field full-width' : 'form-field'}>
                <label className="form-label" htmlFor={field.name}>
                  {field.label}
                </label>

                {field.type === 'select' ? (
                  <select
                    id={field.name}
                    name={field.name}
                    className="form-select"
                    value={form[field.name] ?? ''}
                    onChange={handleChange}
                    required={field.required}
                  >
                    <option value="">Select {field.label}</option>
                    {(field.options || []).map((option) => (
                      <option key={option.value} value={option.value}>
                        {option.label}
                      </option>
                    ))}
                  </select>
                ) : field.type === 'textarea' ? (
                  <textarea
                    id={field.name}
                    name={field.name}
                    className="form-control"
                    rows="3"
                    value={form[field.name] ?? ''}
                    onChange={handleChange}
                    required={field.required}
                  />
                ) : field.type === 'checkbox' ? (
                  <div className="form-check mt-2">
                    <input
                      id={field.name}
                      name={field.name}
                      type="checkbox"
                      className="form-check-input"
                      checked={Boolean(form[field.name])}
                      onChange={handleChange}
                    />
                    <label className="form-check-label" htmlFor={field.name}>
                      {field.helper || field.label}
                    </label>
                  </div>
                ) : (
                  <input
                    id={field.name}
                    name={field.name}
                    type={field.type || 'text'}
                    className="form-control"
                    value={form[field.name] ?? ''}
                    onChange={handleChange}
                    required={field.required}
                    min={field.min}
                    step={field.step}
                  />
                )}
              </div>
            ))}
          </div>

          {error && <div className="alert alert-danger mt-3 mb-0">{error}</div>}

          <div className="form-actions">
            <button type="button" className="btn btn-outline-secondary" onClick={resetForm}>
              Cancel
            </button>
            <button type="submit" className="btn btn-primary" disabled={saving}>
              {saving ? 'Saving...' : editingRow ? 'Save Changes' : 'Create Record'}
            </button>
          </div>
        </form>
      )}

      <div className="content-card shadow-sm master-data-list">
        <div className="master-data-toolbar">
          <div>
            <strong>{rows.length} records</strong>
            <span>Search, filter, create, update, and delete {title.toLowerCase()} data.</span>
          </div>
          <div className="master-data-filters">
            <input
              type="search"
              className="form-control"
              placeholder="Search name/code..."
              value={search}
              onChange={(event) => setSearch(event.target.value)}
            />
            <select
              className="form-select"
              value={status}
              onChange={(event) => setStatus(event.target.value)}
            >
              <option value="">All Status</option>
              {STATUS_OPTIONS.map((option) => (
                <option key={option.value} value={option.value}>
                  {option.label}
                </option>
              ))}
            </select>
            {(filters || []).map((filter) => (
              <select
                key={filter.name}
                name={filter.name}
                className="form-select"
                value={extraFilters[filter.name] || ''}
                onChange={handleExtraFilterChange}
              >
                <option value="">{filter.placeholder}</option>
                {(filter.options || []).map((option) => (
                  <option key={option.value} value={option.value}>
                    {option.label}
                  </option>
                ))}
              </select>
            ))}
            <button type="button" className="btn btn-outline-secondary" onClick={fetchRows}>
              Refresh
            </button>
          </div>
        </div>

        {error && !showForm && <div className="alert alert-danger">{error}</div>}

        <div className="table-responsive">
          <table className="table master-data-table align-middle">
            <thead>
              <tr>
                {columns.map((column) => (
                  <th key={column.header}>{column.header}</th>
                ))}
                <th className="text-end">Action</th>
              </tr>
            </thead>
            <tbody>
              {loading ? (
                <tr>
                  <td colSpan={columns.length + 1}>Loading data...</td>
                </tr>
              ) : rows.length === 0 ? (
                <tr>
                  <td colSpan={columns.length + 1}>No data found.</td>
                </tr>
              ) : (
                rows.map((row) => (
                  <tr key={row.id}>
                    {columns.map((column) => (
                      <td key={`${row.id}-${column.header}`}>
                        {column.badge ? (
                          <span className={`status-badge ${getColumnValue(row, column)}`}>
                            {column.format ? column.format(getColumnValue(row, column), row) : getColumnValue(row, column)}
                          </span>
                        ) : (
                          column.format ? column.format(getColumnValue(row, column), row) : getColumnValue(row, column) || '-'
                        )}
                      </td>
                    ))}
                    <td className="text-end">
                      <div className="table-actions">
                        <button type="button" className="btn btn-sm btn-outline-primary" onClick={() => handleEdit(row)}>
                          Edit
                        </button>
                        <button type="button" className="btn btn-sm btn-outline-danger" onClick={() => handleDelete(row)}>
                          Delete
                        </button>
                      </div>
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

export default MasterDataPage;
