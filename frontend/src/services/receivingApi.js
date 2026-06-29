import apiClient from './apiClient.js';

export const receivingApi = {
  async list(params = {}) {
    const response = await apiClient.get('/api/v1/receivings', { params });
    return response.data?.data || [];
  },

  async show(id) {
    const response = await apiClient.get(`/api/v1/receivings/${id}`);
    return response.data?.data;
  },

  async create(payload) {
    const response = await apiClient.post('/api/v1/receivings', {
      receiving: payload,
    });
    return response.data?.data;
  },

  async update(id, payload) {
    const response = await apiClient.put(`/api/v1/receivings/${id}`, {
      receiving: payload,
    });
    return response.data?.data;
  },

  async remove(id) {
    await apiClient.delete(`/api/v1/receivings/${id}`);
  },

  async submit(id) {
    const response = await apiClient.post(`/api/v1/receivings/${id}/submit`);
    return response.data?.data;
  },

  async cancel(id) {
    const response = await apiClient.post(`/api/v1/receivings/${id}/cancel`);
    return response.data?.data;
  },

  async incomingQc(receivingItemId, payload) {
    const response = await apiClient.post(`/api/v1/receiving_items/${receivingItemId}/incoming_qc`, {
      quality_check: payload,
    });
    return response.data?.data;
  },

  async qualityChecks(params = {}) {
    const response = await apiClient.get('/api/v1/quality_checks', { params });
    return response.data?.data || [];
  },
};

export default receivingApi;
