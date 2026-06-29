import apiClient from './apiClient.js';

export const manufacturingApi = {
  async recipes(params = {}) {
    const response = await apiClient.get('/api/v1/recipes', { params });
    return response.data?.data || [];
  },

  async recipe(id) {
    const response = await apiClient.get(`/api/v1/recipes/${id}`);
    return response.data?.data;
  },

  async createRecipe(payload) {
    const response = await apiClient.post('/api/v1/recipes', { recipe: payload });
    return response.data?.data;
  },

  async updateRecipe(id, payload) {
    const response = await apiClient.put(`/api/v1/recipes/${id}`, { recipe: payload });
    return response.data?.data;
  },

  async deleteRecipe(id) {
    await apiClient.delete(`/api/v1/recipes/${id}`);
  },

  async productionRequests(params = {}) {
    const response = await apiClient.get('/api/v1/production_requests', { params });
    return response.data?.data || [];
  },

  async createProductionRequest(payload) {
    const response = await apiClient.post('/api/v1/production_requests', { production_request: payload });
    return response.data?.data;
  },

  async updateProductionRequest(id, payload) {
    const response = await apiClient.put(`/api/v1/production_requests/${id}`, { production_request: payload });
    return response.data?.data;
  },

  async recalculateProductionRequest(id) {
    const response = await apiClient.post(`/api/v1/production_requests/${id}/recalculate`);
    return response.data?.data;
  },

  async approveProductionRequest(id) {
    const response = await apiClient.post(`/api/v1/production_requests/${id}/approve`);
    return response.data?.data;
  },

  async cancelProductionRequest(id) {
    const response = await apiClient.post(`/api/v1/production_requests/${id}/cancel`);
    return response.data?.data;
  },
};

export default manufacturingApi;
