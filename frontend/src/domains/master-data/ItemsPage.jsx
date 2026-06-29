import { useEffect, useMemo, useState } from 'react';
import MasterDataPage from './MasterDataPage.jsx';
import masterDataApi from '../../services/masterDataApi.js';
import { formatItemType, ITEM_TYPE_OPTIONS, STATUS_OPTIONS } from './masterDataConstants.js';

const columns = [
  { header: 'SKU', accessor: 'sku' },
  { header: 'Item Name', accessor: 'name' },
  { header: 'Type', accessor: 'item_type', format: formatItemType },
  { header: 'Category', accessor: (row) => row.item_category?.name },
  { header: 'Unit', accessor: (row) => row.unit?.code },
  { header: 'Min Stock', accessor: 'minimum_stock' },
  { header: 'Lot', accessor: (row) => (row.track_lot ? 'Yes' : 'No') },
  { header: 'Expiry', accessor: (row) => (row.track_expiry ? 'Yes' : 'No') },
  { header: 'Status', accessor: 'status', badge: true },
];

function ItemsPage() {
  const [units, setUnits] = useState([]);
  const [categories, setCategories] = useState([]);

  useEffect(() => {
    Promise.all([
      masterDataApi.list('units', { status: 'active' }),
      masterDataApi.list('itemCategories', { status: 'active' }),
    ])
      .then(([unitData, categoryData]) => {
        setUnits(unitData);
        setCategories(categoryData);
      })
      .catch(() => {
        setUnits([]);
        setCategories([]);
      });
  }, []);

  const unitOptions = useMemo(
    () => units.map((unit) => ({ value: unit.id, label: `${unit.code} - ${unit.name}` })),
    [units],
  );

  const categoryOptions = useMemo(
    () => categories.map((category) => ({ value: category.id, label: `${category.code} - ${category.name}` })),
    [categories],
  );

  const fields = useMemo(
    () => [
      { name: 'sku', label: 'SKU', required: true },
      { name: 'name', label: 'Item Name', required: true },
      { name: 'item_type', label: 'Item Type', type: 'select', options: ITEM_TYPE_OPTIONS, defaultValue: 'raw_material', required: true },
      { name: 'item_category_id', label: 'Category', type: 'select', options: categoryOptions, required: true },
      { name: 'unit_id', label: 'Unit', type: 'select', options: unitOptions, required: true },
      { name: 'minimum_stock', label: 'Minimum Stock', type: 'number', defaultValue: 0, min: 0, step: '0.001', required: true },
      { name: 'track_lot', label: 'Track Lot', type: 'checkbox', helper: 'Track lot number for this item' },
      { name: 'track_expiry', label: 'Track Expiry', type: 'checkbox', helper: 'Track expiry date for this item' },
      { name: 'status', label: 'Status', type: 'select', options: STATUS_OPTIONS, defaultValue: 'active', required: true },
    ],
    [categoryOptions, unitOptions],
  );

  return (
    <MasterDataPage
      title="Items"
      description="Manage raw materials, packaging materials, semi-finished goods, and finished goods for coffee production."
      resource="items"
      payloadKey="item"
      fields={fields}
      columns={columns}
      filters={[
        { name: 'item_type', placeholder: 'All Item Types', options: ITEM_TYPE_OPTIONS },
        { name: 'item_category_id', placeholder: 'All Categories', options: categoryOptions },
      ]}
    />
  );
}

export default ItemsPage;
