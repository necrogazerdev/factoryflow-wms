export const MATERIAL_ROLES = [
  { value: 'main_ingredient', label: 'Main Ingredient' },
  { value: 'liquid_base', label: 'Liquid Base' },
  { value: 'sweetener', label: 'Sweetener' },
  { value: 'flavoring', label: 'Flavoring' },
  { value: 'packaging', label: 'Packaging' },
  { value: 'label', label: 'Label' },
  { value: 'carton', label: 'Carton' },
];

export const PRODUCTION_STATUSES = [
  { value: '', label: 'All Status' },
  { value: 'draft', label: 'Draft' },
  { value: 'waiting_material', label: 'Waiting Material' },
  { value: 'ready', label: 'Ready' },
  { value: 'approved', label: 'Approved' },
  { value: 'in_progress', label: 'In Progress' },
  { value: 'completed', label: 'Completed' },
  { value: 'cancelled', label: 'Cancelled' },
];

export function formatDecimal(value) {
  const number = Number(value || 0);
  return new Intl.NumberFormat('en-US', {
    minimumFractionDigits: Number.isInteger(number) ? 0 : 3,
    maximumFractionDigits: 3,
  }).format(number);
}

export function formatLabel(value = '') {
  return value.replaceAll('_', ' ');
}


export const MATERIAL_ISSUE_STATUSES = [
  { value: '', label: 'All Status' },
  { value: 'draft', label: 'Draft' },
  { value: 'issued', label: 'Issued' },
  { value: 'cancelled', label: 'Cancelled' },
];

export const PRODUCTION_BATCH_STATUSES = [
  { value: '', label: 'All Status' },
  { value: 'material_issued', label: 'Material Issued' },
  { value: 'in_progress', label: 'In Progress' },
  { value: 'finished', label: 'Finished' },
  { value: 'qc_pending', label: 'QC Pending' },
  { value: 'completed', label: 'Completed' },
  { value: 'cancelled', label: 'Cancelled' },
];


export const FINISHED_GOODS_RECEIPT_STATUSES = [
  { value: '', label: 'All Status' },
  { value: 'qc_pending', label: 'QC Pending' },
  { value: 'completed', label: 'Completed' },
  { value: 'rejected', label: 'Rejected' },
  { value: 'cancelled', label: 'Cancelled' },
];

export const DELIVERY_ORDER_STATUSES = [
  { value: '', label: 'All Status' },
  { value: 'draft', label: 'Draft' },
  { value: 'reserved', label: 'Reserved' },
  { value: 'shipped', label: 'Shipped' },
  { value: 'cancelled', label: 'Cancelled' },
];
