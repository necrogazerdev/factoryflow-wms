import apiClient from './apiClient.js';

export const inventoryApi = {
  async putAwayQueue() {
    const response = await apiClient.get('/api/v1/receiving_items/put_away_queue');
    return response.data?.data || [];
  },

  async putAway(receivingItemId, payload) {
    const response = await apiClient.post(`/api/v1/receiving_items/${receivingItemId}/put_away`, {
      put_away: payload,
    });
    return response.data?.data;
  },

  async inventories(params = {}) {
    const response = await apiClient.get('/api/v1/inventories', { params });
    return response.data?.data || [];
  },

  async stockMovements(params = {}) {
    const response = await apiClient.get('/api/v1/stock_movements', { params });
    return response.data?.data || [];
  },
};

export default inventoryApi;
