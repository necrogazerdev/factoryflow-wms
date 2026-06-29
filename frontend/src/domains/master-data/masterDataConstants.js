export const STATUS_OPTIONS = [
  { value: 'active', label: 'Active' },
  { value: 'inactive', label: 'Inactive' },
];

export const ITEM_TYPE_OPTIONS = [
  { value: 'raw_material', label: 'Raw Material' },
  { value: 'packaging_material', label: 'Packaging Material' },
  { value: 'semi_finished_good', label: 'Semi Finished Good' },
  { value: 'finished_good', label: 'Finished Good' },
];

export const formatItemType = (value) => {
  const option = ITEM_TYPE_OPTIONS.find((itemType) => itemType.value === value);
  return option?.label || value;
};
