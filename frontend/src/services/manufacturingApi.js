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

  async materialIssues(params = {}) {
    const response = await apiClient.get('/api/v1/material_issues', { params });
    return response.data?.data || [];
  },

  async materialIssueQueue(params = {}) {
    const response = await apiClient.get('/api/v1/material_issues/issue_queue', { params });
    return response.data?.data || [];
  },

  async createMaterialIssue(payload) {
    const response = await apiClient.post('/api/v1/material_issues', { material_issue: payload });
    return response.data?.data;
  },

  async issueMaterialIssue(id) {
    const response = await apiClient.post(`/api/v1/material_issues/${id}/issue`);
    return response.data;
  },

  async cancelMaterialIssue(id) {
    const response = await apiClient.post(`/api/v1/material_issues/${id}/cancel`);
    return response.data?.data;
  },

  async productionBatches(params = {}) {
    const response = await apiClient.get('/api/v1/production_batches', { params });
    return response.data?.data || [];
  },

  async startProductionBatch(id) {
    const response = await apiClient.post(`/api/v1/production_batches/${id}/start`);
    return response.data?.data;
  },

  async completeProductionBatch(id, payload) {
    const response = await apiClient.post(`/api/v1/production_batches/${id}/complete_production`, {
      production_output: payload,
    });
    return response.data;
  },

  async cancelProductionBatch(id) {
    const response = await apiClient.post(`/api/v1/production_batches/${id}/cancel`);
    return response.data?.data;
  },

  async finishedGoodsReceipts(params = {}) {
    const response = await apiClient.get('/api/v1/finished_goods_receipts', { params });
    return response.data?.data || [];
  },

  async finalQcReceipt(id, payload) {
    const response = await apiClient.post(`/api/v1/finished_goods_receipts/${id}/final_qc`, {
      final_qc: payload,
    });
    return response.data?.data;
  },

  async cancelFinishedGoodsReceipt(id) {
    const response = await apiClient.post(`/api/v1/finished_goods_receipts/${id}/cancel`);
    return response.data?.data;
  },
};

export default manufacturingApi;