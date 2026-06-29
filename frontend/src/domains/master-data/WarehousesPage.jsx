import MasterDataPage from './MasterDataPage.jsx';
import { STATUS_OPTIONS } from './masterDataConstants.js';

const fields = [
  { name: 'name', label: 'Warehouse Name', required: true },
  { name: 'code', label: 'Code', required: true },
  { name: 'status', label: 'Status', type: 'select', options: STATUS_OPTIONS, defaultValue: 'active', required: true },
  { name: 'address', label: 'Address', type: 'textarea', fullWidth: true },
];

const columns = [
  { header: 'Code', accessor: 'code' },
  { header: 'Warehouse', accessor: 'name' },
  { header: 'Address', accessor: 'address' },
  { header: 'Status', accessor: 'status', badge: true },
];

function WarehousesPage() {
  return (
    <MasterDataPage
      title="Warehouses"
      description="Manage raw material warehouse, finished goods warehouse, and QC hold area master records."
      resource="warehouses"
      payloadKey="warehouse"
      fields={fields}
      columns={columns}
    />
  );
}

export default WarehousesPage;
