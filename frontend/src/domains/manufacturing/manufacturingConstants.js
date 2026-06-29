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
