export default {
  en: {
    CUSTOM_AI_ASSISTANT: {
      TITLE: 'AI Assistant',
      DESCRIPTION:
        'Set up your own AI assistant and remove Your Chat branding. The assistant uses your own API key from OpenAI, Google Gemini, or NVIDIA.',
      LOADING: 'Loading AI assistant settings...',
      LOAD_ERROR: 'Could not load AI assistant settings.',
      SAVE: 'Save',
      SAVE_ERROR: 'Could not save. Please try again.',
      BRANDING: {
        TITLE: 'Branding',
        DESCRIPTION:
          'Hide the "Powered by Your Chat" branding in the widget and help center.',
        HIDE_LABEL: 'Hide Your Chat branding',
        SAVED: 'Branding setting saved.',
      },
      SETTINGS: {
        TITLE: 'Assistant',
        ENABLED_LABEL: 'Enable AI assistant',
        ENABLED_HINT:
          'When enabled, the assistant replies to new website chat messages in the selected inboxes.',
        AI_CONFIGURED: 'API key is configured for this provider.',
        AI_NOT_CONFIGURED:
          'No API key found for {provider}. Set {env} in your environment before the assistant can reply.',
        PROVIDER_LABEL: 'AI provider',
        MODEL_LABEL: 'Model',
        MODEL_DEFAULT: 'Default ({model})',
        INSTRUCTIONS_LABEL: 'Instructions',
        INSTRUCTIONS_PLACEHOLDER:
          'Example: Be friendly. Use short answers. Our refund window is 14 days.',
        MAX_REPLIES_LABEL: 'Max AI replies per conversation',
        DAILY_LIMIT_LABEL: 'Max AI replies per day for this account',
        HANDOFF_LABEL: 'Handoff label',
        HANDOFF_PLACEHOLDER: 'Example: needs-human',
        HANDOFF_TEAM_LABEL: 'Handoff team',
        NO_TEAM: 'No team',
        INBOXES_LABEL: 'Website inboxes',
        INBOXES_EMPTY: 'No website inboxes found.',
        SAVED: 'Assistant settings saved.',
      },
      KNOWLEDGE: {
        TITLE: 'Knowledge',
        DESCRIPTION:
          'The assistant uses these entries and your published help center articles to answer questions.',
        EMPTY: 'No knowledge entries yet.',
        TITLE_LABEL: 'Title',
        TITLE_PLACEHOLDER: 'Example: Refund policy',
        CONTENT_LABEL: 'Content',
        CONTENT_PLACEHOLDER: 'Write the answer the assistant should use.',
        ADD: 'Add entry',
        UPDATE: 'Update entry',
        CANCEL: 'Cancel',
        EDIT: 'Edit',
        DELETE: 'Delete',
        REQUIRED: 'Title and content are required.',
        SAVED: 'Knowledge entry saved.',
        DELETED: 'Knowledge entry deleted.',
      },
      TEST: {
        TITLE: 'Test',
        DESCRIPTION:
          'Try a question with your saved instructions and knowledge. No message is sent to a customer.',
        PLACEHOLDER: 'Example: How long does delivery take?',
        BUTTON: 'Ask assistant',
        REQUIRED: 'Type a question first.',
        REPLY: 'Reply',
        HANDOFF: 'Handoff',
        REASON: 'Reason',
      },
    },
  },
};
