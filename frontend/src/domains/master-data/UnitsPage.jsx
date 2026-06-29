import MasterDataPage from './MasterDataPage.jsx';
import { STATUS_OPTIONS } from './masterDataConstants.js';

const fields = [
  { name: 'name', label: 'Unit Name', required: true },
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

function UnitsPage() {
  return (
    <MasterDataPage
      title="Units"
      description="Manage unit of measure data such as liter, milliliter, kilogram, pieces, bottle, and carton."
      resource="units"
      payloadKey="unit"
      fields={fields}
      columns={columns}
    />
  );
}

export default UnitsPage;
