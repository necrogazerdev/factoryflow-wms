import apiClient from './apiClient.js';

const RESOURCE_ENDPOINTS = {
  units: '/api/v1/units',
  itemCategories: '/api/v1/item_categories',
  suppliers: '/api/v1/suppliers',
  warehouses: '/api/v1/warehouses',
  locations: '/api/v1/locations',
  items: '/api/v1/items',
};

const endpointFor = (resource) => {
  const endpoint = RESOURCE_ENDPOINTS[resource];

  if (!endpoint) {
    throw new Error(`Unknown master data resource: ${resource}`);
  }

  return endpoint;
};

export const masterDataApi = {
  async list(resource, params = {}) {
    const response = await apiClient.get(endpointFor(resource), { params });
    return response.data?.data || [];
  },

  async create(resource, payloadKey, payload) {
    const response = await apiClient.post(endpointFor(resource), {
      [payloadKey]: payload,
    });
    return response.data?.data;
  },

  async update(resource, payloadKey, id, payload) {
    const response = await apiClient.put(`${endpointFor(resource)}/${id}`, {
      [payloadKey]: payload,
    });
    return response.data?.data;
  },

  async remove(resource, id) {
    await apiClient.delete(`${endpointFor(resource)}/${id}`);
  },
};

export default masterDataApi;
