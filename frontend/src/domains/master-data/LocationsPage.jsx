import { useEffect, useMemo, useState } from 'react';
import MasterDataPage from './MasterDataPage.jsx';
import masterDataApi from '../../services/masterDataApi.js';
import { STATUS_OPTIONS } from './masterDataConstants.js';

const columns = [
  { header: 'Full Code', accessor: 'full_code' },
  { header: 'Location', accessor: 'name' },
  { header: 'Warehouse', accessor: (row) => row.warehouse?.name },
  { header: 'Zone', accessor: 'zone' },
  { header: 'Rack', accessor: 'rack' },
  { header: 'Bin', accessor: 'bin' },
  { header: 'Status', accessor: 'status', badge: true },
];

function LocationsPage() {
  const [warehouses, setWarehouses] = useState([]);

  useEffect(() => {
    masterDataApi.list('warehouses', { status: 'active' }).then(setWarehouses).catch(() => setWarehouses([]));
  }, []);

  const warehouseOptions = useMemo(
    () => warehouses.map((warehouse) => ({ value: warehouse.id, label: `${warehouse.code} - ${warehouse.name}` })),
    [warehouses],
  );

  const fields = useMemo(
    () => [
      { name: 'warehouse_id', label: 'Warehouse', type: 'select', options: warehouseOptions, required: true },
      { name: 'name', label: 'Location Name', required: true },
      { name: 'code', label: 'Location Code', required: true },
      { name: 'zone', label: 'Zone' },
      { name: 'rack', label: 'Rack' },
      { name: 'bin', label: 'Bin' },
      { name: 'status', label: 'Status', type: 'select', options: STATUS_OPTIONS, defaultValue: 'active', required: true },
    ],
    [warehouseOptions],
  );

  return (
    <MasterDataPage
      title="Locations"
      description="Manage bin locations using warehouse, zone, rack, and bin structure for put away and inventory placement."
      resource="locations"
      payloadKey="location"
      fields={fields}
      columns={columns}
      filters={[{ name: 'warehouse_id', placeholder: 'All Warehouses', options: warehouseOptions }]}
    />
  );
}

export default LocationsPage;
