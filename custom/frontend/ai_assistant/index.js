import router from 'dashboard/routes';
import '../paid_strip/index.js';
import { frontendURL } from 'dashboard/helper/URLHelper';
import SettingsWrapper from 'dashboard/routes/dashboard/settings/SettingsWrapper.vue';
import i18nMessages from 'dashboard/i18n';
import messages from './i18n';
import AiAssistantSettings from './Index.vue';

i18nMessages.en = { ...(i18nMessages.en || {}), ...messages.en };

const settingsRoute = {
  path: frontendURL('accounts/:accountId/settings/ai-assistant'),
  component: SettingsWrapper,
  children: [
    {
      path: '',
      name: 'custom_ai_assistant_settings',
      meta: { permissions: ['administrator'] },
      component: AiAssistantSettings,
    },
  ],
};

if (!router.hasRoute('custom_ai_assistant_settings')) {
  router.addRoute(settingsRoute);
}
