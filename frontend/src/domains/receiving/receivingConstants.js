export const RECEIVING_STATUS_OPTIONS = [
  { value: 'draft', label: 'Draft' },
  { value: 'received', label: 'Received' },
  { value: 'qc_pending', label: 'QC Pending' },
  { value: 'qc_completed', label: 'QC Completed' },
  { value: 'partially_accepted', label: 'Partially Accepted' },
  { value: 'rejected', label: 'Rejected' },
  { value: 'completed', label: 'Completed' },
  { value: 'cancelled', label: 'Cancelled' },
];

export const QC_STATUS_OPTIONS = [
  { value: 'pending', label: 'Pending' },
  { value: 'passed', label: 'Passed' },
  { value: 'partial_passed', label: 'Partial Passed' },
  { value: 'rejected', label: 'Rejected' },
];

export const formatStatus = (value = '') =>
  value
    .split('_')
    .map((word) => word.charAt(0).toUpperCase() + word.slice(1))
    .join(' ');

export const formatDecimal = (value) => {
  if (value === null || value === undefined || value === '') return '0';
  const number = Number(value);
  return Number.isNaN(number) ? value : number.toLocaleString('en-US', { maximumFractionDigits: 3 });
};
