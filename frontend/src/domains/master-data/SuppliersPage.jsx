import MasterDataPage from './MasterDataPage.jsx';
import { STATUS_OPTIONS } from './masterDataConstants.js';

const fields = [
  { name: 'name', label: 'Supplier Name', required: true },
  { name: 'code', label: 'Code', required: true },
  { name: 'contact_person', label: 'Contact Person' },
  { name: 'phone', label: 'Phone' },
  { name: 'email', label: 'Email', type: 'email' },
  { name: 'status', label: 'Status', type: 'select', options: STATUS_OPTIONS, defaultValue: 'active', required: true },
  { name: 'address', label: 'Address', type: 'textarea', fullWidth: true },
];

const columns = [
  { header: 'Code', accessor: 'code' },
  { header: 'Supplier', accessor: 'name' },
  { header: 'Contact', accessor: 'contact_person' },
  { header: 'Phone', accessor: 'phone' },
  { header: 'Email', accessor: 'email' },
  { header: 'Status', accessor: 'status', badge: true },
];

function SuppliersPage() {
  return (
    <MasterDataPage
      title="Suppliers"
      description="Manage supplier profiles for coffee raw materials, syrup, dairy, bottle, cap, label, and packaging supply."
      resource="suppliers"
      payloadKey="supplier"
      fields={fields}
      columns={columns}
    />
  );
}

export default SuppliersPage;
