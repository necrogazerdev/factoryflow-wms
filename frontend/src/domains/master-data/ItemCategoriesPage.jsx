import MasterDataPage from './MasterDataPage.jsx';
import { STATUS_OPTIONS } from './masterDataConstants.js';

const fields = [
  { name: 'name', label: 'Category Name', required: true },
  { name: 'code', label: 'Code', required: true },
  { name: 'status', label: 'Status', type: 'select', options: STATUS_OPTIONS, defaultValue: 'active', required: true },
  { name: 'description', label: 'Description', type: 'textarea', fullWidth: true },
];

const columns = [
  { header: 'Code', accessor: 'code' },
  { header: 'Name', accessor: 'name' },
  { header: 'Description', accessor: 'description' },
  { header: 'Status', accessor: 'status', badge: true },
];

function ItemCategoriesPage() {
  return (
    <MasterDataPage
      title="Item Categories"
      description="Group raw materials, packaging materials, and finished goods into manageable categories."
      resource="itemCategories"
      payloadKey="item_category"
      fields={fields}
      columns={columns}
    />
  );
}

export default ItemCategoriesPage;
