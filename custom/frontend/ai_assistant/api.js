const basePath = accountId => `api/v1/accounts/${accountId}/custom_ai`;

export default {
  getSettings(accountId) {
    return window.axios.get(`${basePath(accountId)}/settings`);
  },
  updateSettings(accountId, payload) {
    return window.axios.patch(`${basePath(accountId)}/settings`, payload);
  },
  getBranding(accountId) {
    return window.axios.get(`${basePath(accountId)}/branding`);
  },
  updateBranding(accountId, payload) {
    return window.axios.patch(`${basePath(accountId)}/branding`, payload);
  },
  getKnowledgeEntries(accountId) {
    return window.axios.get(`${basePath(accountId)}/knowledge_entries`);
  },
  createKnowledgeEntry(accountId, payload) {
    return window.axios.post(`${basePath(accountId)}/knowledge_entries`, payload);
  },
  updateKnowledgeEntry(accountId, id, payload) {
    return window.axios.patch(
      `${basePath(accountId)}/knowledge_entries/${id}`,
      payload
    );
  },
  deleteKnowledgeEntry(accountId, id) {
    return window.axios.delete(
      `${basePath(accountId)}/knowledge_entries/${id}`
    );
  },
  testMessage(accountId, payload) {
    return window.axios.post(`${basePath(accountId)}/test_messages`, payload);
  },
  getInboxes(accountId) {
    return window.axios.get(`api/v1/accounts/${accountId}/inboxes`);
  },
  getTeams(accountId) {
    return window.axios.get(`api/v1/accounts/${accountId}/teams`);
  },
};
