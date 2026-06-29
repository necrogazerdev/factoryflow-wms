export const INVENTORY_TYPE_OPTIONS = [
  { value: 'raw_material', label: 'Raw Material' },
  { value: 'packaging_material', label: 'Packaging Material' },
  { value: 'finished_good', label: 'Finished Good' },
];

export const STOCK_MOVEMENT_TYPE_OPTIONS = [
  { value: 'receiving', label: 'Receiving' },
  { value: 'qc_pass', label: 'QC Pass' },
  { value: 'qc_reject', label: 'QC Reject' },
  { value: 'put_away', label: 'Put Away' },
  { value: 'material_issue', label: 'Material Issue' },
  { value: 'production_output', label: 'Production Output' },
  { value: 'final_qc_pass', label: 'Final QC Pass' },
  { value: 'final_qc_reject', label: 'Final QC Reject' },
  { value: 'delivery_reserved', label: 'Delivery Reserved' },
  { value: 'delivery_shipped', label: 'Delivery Shipped' },
  { value: 'cancelled_reservation', label: 'Cancelled Reservation' },
  { value: 'reserved', label: 'Reserved' },
  { value: 'shipped', label: 'Shipped' },
  { value: 'adjustment', label: 'Adjustment' },
];

export const formatDecimal = (value) => {
  if (value === null || value === undefined || value === '') return '0';
  const number = Number(value);
  return Number.isNaN(number) ? value : number.toLocaleString('en-US', { maximumFractionDigits: 3 });
};

export const formatLabel = (value = '') =>
  value
    .split('_')
    .map((word) => word.charAt(0).toUpperCase() + word.slice(1))
    .join(' ');
