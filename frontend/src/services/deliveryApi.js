import apiClient from './apiClient.js';

export const deliveryApi = {
  async deliveryOrders(params = {}) {
    const response = await apiClient.get('/api/v1/delivery_orders', { params });
    return response.data?.data || [];
  },

  async createDeliveryOrder(payload) {
    const response = await apiClient.post('/api/v1/delivery_orders', { delivery_order: payload });
    return response.data?.data;
  },

  async updateDeliveryOrder(id, payload) {
    const response = await apiClient.put(`/api/v1/delivery_orders/${id}`, { delivery_order: payload });
    return response.data?.data;
  },

  async reserveDeliveryOrder(id) {
    const response = await apiClient.post(`/api/v1/delivery_orders/${id}/reserve`);
    return response.data?.data;
  },

  async shipDeliveryOrder(id) {
    const response = await apiClient.post(`/api/v1/delivery_orders/${id}/ship`);
    return response.data?.data;
  },

  async cancelDeliveryOrder(id) {
    const response = await apiClient.post(`/api/v1/delivery_orders/${id}/cancel`);
    return response.data?.data;
  },

  async deleteDeliveryOrder(id) {
    await apiClient.delete(`/api/v1/delivery_orders/${id}`);
  },
};

export default deliveryApi;
