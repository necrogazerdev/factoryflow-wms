import { useCallback, useEffect, useMemo, useState } from 'react';
import manufacturingApi from '../../services/manufacturingApi.js';
import masterDataApi from '../../services/masterDataApi.js';
import { MATERIAL_ROLES, formatDecimal, formatLabel } from './manufacturingConstants.js';

const emptyMaterial = {
  material_item_id: '',
  quantity: '',
  material_role: 'main_ingredient',
  notes: '',
};

const emptyForm = {
  id: null,
  finished_good_id: '',
  name: '',
  version: 'v1',
  output_quantity: 1,
  status: 'active',
  notes: '',
  materials: [{ ...emptyMaterial }],
};

function RecipesPage() {
  const [recipes, setRecipes] = useState([]);
  const [items, setItems] = useState([]);
  const [loading, setLoading] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');
  const [filters, setFilters] = useState({ q: '', status: '' });
  const [form, setForm] = useState(emptyForm);

  const finishedGoods = useMemo(
    () => items.filter((item) => item.item_type === 'finished_good'),
    [items]
  );

  const consumableItems = useMemo(
    () => items.filter((item) => ['raw_material', 'packaging_material', 'semi_finished_good'].includes(item.item_type)),
    [items]
  );

  const fetchData = useCallback(async () => {
    setLoading(true);
    setError('');

    try {
      const [recipeData, itemData] = await Promise.all([
        manufacturingApi.recipes(filters),
        masterDataApi.list('items', { status: 'active' }),
      ]);
      setRecipes(recipeData);
      setItems(itemData);
    } catch (fetchError) {
      setError(fetchError.response?.data?.error || 'Failed to load recipes.');
    } finally {
      setLoading(false);
    }
  }, [filters]);

  useEffect(() => {
    fetchData();
  }, [fetchData]);

  const selectedFinishedGood = finishedGoods.find((item) => String(item.id) === String(form.finished_good_id));

  const updateForm = (key, value) => {
    setForm((current) => {
      const next = { ...current, [key]: value };
      if (key === 'finished_good_id') {
        const finishedGood = finishedGoods.find((item) => String(item.id) === String(value));
        if (finishedGood && !current.id) {
          next.name = `${finishedGood.name} Recipe`;
        }
      }
      return next;
    });
  };

  const updateMaterial = (index, key, value) => {
    setForm((current) => ({
      ...current,
      materials: current.materials.map((material, materialIndex) => (
        materialIndex === index ? { ...material, [key]: value } : material
      )),
    }));
  };

  const addMaterial = () => {
    setForm((current) => ({ ...current, materials: [...current.materials, { ...emptyMaterial }] }));
  };

  const removeMaterial = (index) => {
    setForm((current) => ({
      ...current,
      materials: current.materials.length === 1
        ? [{ ...emptyMaterial }]
        : current.materials.filter((_, materialIndex) => materialIndex !== index),
    }));
  };

  const resetForm = () => {
    setForm(emptyForm);
    setError('');
    setSuccess('');
  };

  const editRecipe = (recipe) => {
    setForm({
      id: recipe.id,
      finished_good_id: recipe.finished_good_id,
      name: recipe.name,
      version: recipe.version,
      output_quantity: recipe.output_quantity,
      status: recipe.status,
      notes: recipe.notes || '',
      materials: recipe.materials?.length ? recipe.materials.map((material) => ({
        material_item_id: material.material_item_id,
        quantity: material.quantity,
        material_role: material.material_role,
        notes: material.notes || '',
      })) : [{ ...emptyMaterial }],
    });
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  const handleSubmit = async (event) => {
    event.preventDefault();
    setSubmitting(true);
    setError('');
    setSuccess('');

    try {
      const payload = {
        ...form,
        materials: form.materials.filter((material) => material.material_item_id && material.quantity),
      };

      if (form.id) {
        await manufacturingApi.updateRecipe(form.id, payload);
        setSuccess('Recipe updated successfully.');
      } else {
        await manufacturingApi.createRecipe(payload);
        setSuccess('Recipe created successfully.');
      }

      setForm(emptyForm);
      await fetchData();
    } catch (submitError) {
      setError(submitError.response?.data?.errors?.join(', ') || submitError.response?.data?.error || 'Failed to save recipe.');
    } finally {
      setSubmitting(false);
    }
  };

  const deleteRecipe = async (recipe) => {
    if (!window.confirm(`Delete ${recipe.name}?`)) return;
    setError('');
    setSuccess('');

    try {
      await manufacturingApi.deleteRecipe(recipe.id);
      setSuccess('Recipe deleted successfully.');
      await fetchData();
    } catch (deleteError) {
      setError(deleteError.response?.data?.errors?.join(', ') || deleteError.response?.data?.error || 'Failed to delete recipe.');
    }
  };

  return (
    <section className="page-section operation-page">
      <div className="page-heading master-data-heading">
        <div>
          <p>Manufacturing Master</p>
          <h1>Recipe / BOM</h1>
          <span>Define per-bottle material requirements for each finished goods coffee product.</span>
        </div>
        <button type="button" className="btn btn-outline-secondary" onClick={fetchData} disabled={loading}>Refresh</button>
      </div>

      {error && <div className="alert alert-danger">{error}</div>}
      {success && <div className="alert alert-success">{success}</div>}

      <form className="content-card shadow-sm master-data-form" onSubmit={handleSubmit}>
        <div className="master-data-form-header">
          <div>
            <h2>{form.id ? 'Edit Recipe' : 'Create Recipe'}</h2>
            <p>Use the same unit as each material base unit. Liquid ingredients are stored as liter per bottle in this MVP.</p>
          </div>
          {form.id && <button type="button" className="btn btn-light" onClick={resetForm}>Cancel Edit</button>}
        </div>

        <div className="form-grid">
          <label>
            Finished Good
            <select className="form-select" value={form.finished_good_id} onChange={(event) => updateForm('finished_good_id', event.target.value)} required>
              <option value="">Select finished good</option>
              {finishedGoods.map((item) => <option key={item.id} value={item.id}>{item.sku} - {item.name}</option>)}
            </select>
          </label>
          <label>
            Recipe Name
            <input className="form-control" value={form.name} onChange={(event) => updateForm('name', event.target.value)} required />
          </label>
          <label>
            Version
            <input className="form-control" value={form.version} onChange={(event) => updateForm('version', event.target.value)} required />
          </label>
          <label>
            Output Qty
            <input type="number" step="0.001" min="0" className="form-control" value={form.output_quantity} onChange={(event) => updateForm('output_quantity', event.target.value)} required />
            <small>{selectedFinishedGood?.unit?.code || 'bottle'} per recipe base</small>
          </label>
        </div>

        <label className="form-full mt-3">
          Notes
          <textarea className="form-control" rows="2" value={form.notes} onChange={(event) => updateForm('notes', event.target.value)} />
        </label>

        <div className="section-divider">
          <div>
            <strong>Recipe Materials</strong>
            <span>Add raw materials and packaging materials required for this recipe.</span>
          </div>
          <button type="button" className="btn btn-outline-primary btn-sm" onClick={addMaterial}>Add Material</button>
        </div>

        <div className="recipe-material-list">
          {form.materials.map((material, index) => {
            const selectedMaterial = consumableItems.find((item) => String(item.id) === String(material.material_item_id));
            return (
              <div className="recipe-material-row" key={`${index}-${material.material_item_id || 'new'}`}>
                <label>
                  Material
                  <select className="form-select" value={material.material_item_id} onChange={(event) => updateMaterial(index, 'material_item_id', event.target.value)} required>
                    <option value="">Select material</option>
                    {consumableItems.map((item) => <option key={item.id} value={item.id}>{item.sku} - {item.name}</option>)}
                  </select>
                </label>
                <label>
                  Qty per Output
                  <input type="number" step="0.000001" min="0" className="form-control" value={material.quantity} onChange={(event) => updateMaterial(index, 'quantity', event.target.value)} required />
                  <small>{selectedMaterial?.unit?.code || 'unit'}</small>
                </label>
                <label>
                  Role
                  <select className="form-select" value={material.material_role} onChange={(event) => updateMaterial(index, 'material_role', event.target.value)}>
                    {MATERIAL_ROLES.map((role) => <option key={role.value} value={role.value}>{role.label}</option>)}
                  </select>
                </label>
                <div className="receiving-row-action">
                  <button type="button" className="btn btn-outline-danger btn-sm" onClick={() => removeMaterial(index)}>Remove</button>
                </div>
              </div>
            );
          })}
        </div>

        <div className="form-actions">
          <button type="button" className="btn btn-light" onClick={resetForm}>Reset</button>
          <button type="submit" className="btn btn-primary" disabled={submitting}>{submitting ? 'Saving...' : 'Save Recipe'}</button>
        </div>
      </form>

      <div className="content-card shadow-sm master-data-list mt-4">
        <div className="master-data-toolbar">
          <div>
            <strong>{recipes.length} recipes</strong>
            <span>Active BOM definitions for finished goods products.</span>
          </div>
          <div className="master-data-filters">
            <input className="form-control" placeholder="Search recipe/product..." value={filters.q} onChange={(event) => setFilters((current) => ({ ...current, q: event.target.value }))} />
            <select className="form-select" value={filters.status} onChange={(event) => setFilters((current) => ({ ...current, status: event.target.value }))}>
              <option value="">All Status</option>
              <option value="active">Active</option>
              <option value="inactive">Inactive</option>
            </select>
          </div>
        </div>

        <div className="table-responsive">
          <table className="table master-data-table align-middle">
            <thead>
              <tr>
                <th>Recipe</th>
                <th>Output</th>
                <th>Version</th>
                <th>Materials</th>
                <th>Status</th>
                <th className="text-end">Action</th>
              </tr>
            </thead>
            <tbody>
              {loading ? (
                <tr><td colSpan="6">Loading recipes...</td></tr>
              ) : recipes.length === 0 ? (
                <tr><td colSpan="6">No recipes found.</td></tr>
              ) : recipes.map((recipe) => (
                <tr key={recipe.id}>
                  <td><strong>{recipe.name}</strong><span>{recipe.finished_good?.sku} - {recipe.finished_good?.name}</span></td>
                  <td>{formatDecimal(recipe.output_quantity)} {recipe.finished_good?.unit?.code}</td>
                  <td>{recipe.version}</td>
                  <td>
                    <strong>{recipe.material_count} materials</strong>
                    <span>{recipe.materials?.slice(0, 3).map((material) => material.material_item?.sku).join(', ')}{recipe.material_count > 3 ? '...' : ''}</span>
                  </td>
                  <td><span className={`status-badge ${recipe.status}`}>{formatLabel(recipe.status)}</span></td>
                  <td>
                    <div className="table-actions">
                      <button type="button" className="btn btn-sm btn-light" onClick={() => editRecipe(recipe)}>Edit</button>
                      <button type="button" className="btn btn-sm btn-outline-danger" onClick={() => deleteRecipe(recipe)}>Delete</button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </section>
  );
}

export default RecipesPage;
