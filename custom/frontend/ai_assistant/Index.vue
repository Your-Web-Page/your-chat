<script setup>
import { computed, onMounted, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useAlert } from 'dashboard/composables';
import { useMapGetter } from 'dashboard/composables/store';
import SettingsLayout from 'dashboard/routes/dashboard/settings/SettingsLayout.vue';
import Button from 'dashboard/components-next/button/Button.vue';
import Input from 'dashboard/components-next/input/Input.vue';
import api from './api';

const TEXTAREA_CLASS =
  'block w-full rounded-lg border-none outline outline-1 outline-offset-[-1px] outline-n-weak bg-n-alpha-black2 px-3 py-2.5 text-sm text-n-slate-12 placeholder:text-n-slate-10 focus:outline-n-brand';
const SELECT_CLASS =
  'block w-full rounded-lg border-none outline outline-1 outline-offset-[-1px] outline-n-weak bg-n-alpha-black2 px-3 py-2.5 text-sm text-n-slate-12 focus:outline-n-brand';
const LABEL_CLASS = 'text-heading-3 text-n-slate-12';
const SECTION_CLASS =
  'flex flex-col gap-3 rounded-xl border border-n-weak p-4';

const DEFAULT_SETTINGS = {
  enabled: false,
  provider: 'openai',
  model: '',
  providers: [],
  instructions: '',
  max_replies_per_conversation: 5,
  daily_reply_limit: 200,
  handoff_label: '',
  handoff_team_id: null,
  inbox_ids: [],
  ai_configured: false,
};

const { t } = useI18n();
const currentAccountId = useMapGetter('getCurrentAccountId');

const loading = ref(true);
const savingBranding = ref(false);
const savingSettings = ref(false);
const savingEntry = ref(false);
const testing = ref(false);

const hideBranding = ref(false);
const settings = ref({ ...DEFAULT_SETTINGS });
const inboxes = ref([]);
const teams = ref([]);
const entries = ref([]);
const entryForm = ref({ id: null, title: '', content: '' });
const testQuestion = ref('');
const testResult = ref(null);
const testError = ref('');

const currentProvider = computed(() => {
  const list = settings.value.providers || [];
  return (
    list.find(provider => provider.id === settings.value.provider) ||
    list[0] ||
    null
  );
});
const aiConfigured = computed(() =>
  Boolean(currentProvider.value?.configured)
);

const onProviderChange = () => {
  settings.value.model = '';
};

const errorMessage = (error, fallback) =>
  error?.response?.data?.error || error?.message || fallback;

const applySettings = data => {
  const incoming = data || {};
  settings.value = {
    ...DEFAULT_SETTINGS,
    ...incoming,
    provider: incoming.provider || 'openai',
    model: incoming.model || '',
    providers: incoming.providers || [],
    instructions: incoming.instructions || '',
    handoff_label: incoming.handoff_label || '',
    handoff_team_id: incoming.handoff_team_id || null,
    max_replies_per_conversation: Number(
      incoming.max_replies_per_conversation || 5
    ),
    daily_reply_limit: Number(incoming.daily_reply_limit || 200),
    inbox_ids: (incoming.inbox_ids || []).map(Number),
  };
};

const loadEntries = async () => {
  try {
    const response = await api.getKnowledgeEntries(currentAccountId.value);
    entries.value = response.data?.payload || response.data || [];
  } catch (error) {
    useAlert(errorMessage(error, t('CUSTOM_AI_ASSISTANT.LOAD_ERROR')));
  }
};

const loadData = async () => {
  loading.value = true;
  try {
    const accountId = currentAccountId.value;
    const [settingsResponse, inboxesResponse, teamsResponse, brandingResponse] =
      await Promise.all([
        api.getSettings(accountId),
        api.getInboxes(accountId),
        api.getTeams(accountId),
        api.getBranding(accountId),
      ]);
    applySettings(settingsResponse.data);
    hideBranding.value = Boolean(brandingResponse.data?.hide_branding);
    const inboxList =
      inboxesResponse.data?.payload || inboxesResponse.data || [];
    inboxes.value = inboxList.filter(
      inbox => inbox.channel_type === 'Channel::WebWidget'
    );
    teams.value = teamsResponse.data || [];
    await loadEntries();
  } catch (error) {
    useAlert(errorMessage(error, t('CUSTOM_AI_ASSISTANT.LOAD_ERROR')));
  } finally {
    loading.value = false;
  }
};

const saveBranding = async () => {
  savingBranding.value = true;
  try {
    const response = await api.updateBranding(currentAccountId.value, {
      hide_branding: hideBranding.value,
    });
    hideBranding.value = Boolean(response.data?.hide_branding);
    useAlert(t('CUSTOM_AI_ASSISTANT.BRANDING.SAVED'));
  } catch (error) {
    useAlert(errorMessage(error, t('CUSTOM_AI_ASSISTANT.SAVE_ERROR')));
  } finally {
    savingBranding.value = false;
  }
};

const toggleInbox = inboxId => {
  const ids = settings.value.inbox_ids || [];
  settings.value.inbox_ids = ids.includes(inboxId)
    ? ids.filter(id => id !== inboxId)
    : [...ids, inboxId];
};

const saveSettings = async () => {
  savingSettings.value = true;
  try {
    const current = settings.value;
    const response = await api.updateSettings(currentAccountId.value, {
      enabled: current.enabled,
      provider: current.provider,
      model: current.model,
      instructions: current.instructions,
      max_replies_per_conversation: Number(
        current.max_replies_per_conversation
      ),
      daily_reply_limit: Number(current.daily_reply_limit),
      handoff_label: current.handoff_label,
      handoff_team_id: current.handoff_team_id
        ? Number(current.handoff_team_id)
        : null,
      inbox_ids: (current.inbox_ids || []).map(Number),
    });
    applySettings(response.data);
    useAlert(t('CUSTOM_AI_ASSISTANT.SETTINGS.SAVED'));
  } catch (error) {
    useAlert(errorMessage(error, t('CUSTOM_AI_ASSISTANT.SAVE_ERROR')));
  } finally {
    savingSettings.value = false;
  }
};

const resetEntryForm = () => {
  entryForm.value = { id: null, title: '', content: '' };
};

const editEntry = entry => {
  entryForm.value = {
    id: entry.id,
    title: entry.title,
    content: entry.content,
  };
};

const submitEntry = async () => {
  const { id, title, content } = entryForm.value;
  if (!title.trim() || !content.trim()) {
    useAlert(t('CUSTOM_AI_ASSISTANT.KNOWLEDGE.REQUIRED'));
    return;
  }
  savingEntry.value = true;
  try {
    const payload = { title: title.trim(), content: content.trim() };
    if (id) {
      await api.updateKnowledgeEntry(currentAccountId.value, id, payload);
    } else {
      await api.createKnowledgeEntry(currentAccountId.value, payload);
    }
    resetEntryForm();
    await loadEntries();
    useAlert(t('CUSTOM_AI_ASSISTANT.KNOWLEDGE.SAVED'));
  } catch (error) {
    useAlert(errorMessage(error, t('CUSTOM_AI_ASSISTANT.SAVE_ERROR')));
  } finally {
    savingEntry.value = false;
  }
};

const deleteEntry = async entry => {
  try {
    await api.deleteKnowledgeEntry(currentAccountId.value, entry.id);
    if (entryForm.value.id === entry.id) resetEntryForm();
    await loadEntries();
    useAlert(t('CUSTOM_AI_ASSISTANT.KNOWLEDGE.DELETED'));
  } catch (error) {
    useAlert(errorMessage(error, t('CUSTOM_AI_ASSISTANT.SAVE_ERROR')));
  }
};

const runTest = async () => {
  const question = testQuestion.value.trim();
  testError.value = '';
  testResult.value = null;
  if (!question) {
    testError.value = t('CUSTOM_AI_ASSISTANT.TEST.REQUIRED');
    return;
  }
  testing.value = true;
  try {
    const response = await api.testMessage(currentAccountId.value, {
      question,
    });
    testResult.value = {
      action: response.data?.action || 'reply',
      reply: response.data?.reply || '',
      reason: response.data?.reason || '',
    };
  } catch (error) {
    testError.value = errorMessage(error, t('CUSTOM_AI_ASSISTANT.SAVE_ERROR'));
  } finally {
    testing.value = false;
  }
};

onMounted(loadData);
</script>

<template>
  <SettingsLayout
    :is-loading="loading"
    :loading-message="$t('CUSTOM_AI_ASSISTANT.LOADING')"
  >
    <template #header>
      <div class="flex flex-col gap-1">
        <h1 class="text-heading-1 text-n-slate-12">
          {{ $t('CUSTOM_AI_ASSISTANT.TITLE') }}
        </h1>
        <p class="text-body-main text-n-slate-11">
          {{ $t('CUSTOM_AI_ASSISTANT.DESCRIPTION') }}
        </p>
      </div>
    </template>

    <template #body>
      <div class="flex flex-col gap-6 pb-8 max-w-3xl">
        <section :class="SECTION_CLASS">
          <div class="flex flex-col gap-1">
            <h2 class="text-heading-2 text-n-slate-12">
              {{ $t('CUSTOM_AI_ASSISTANT.BRANDING.TITLE') }}
            </h2>
            <p class="text-body-main text-n-slate-11">
              {{ $t('CUSTOM_AI_ASSISTANT.BRANDING.DESCRIPTION') }}
            </p>
          </div>
          <label class="flex items-center gap-2 text-body-main text-n-slate-12">
            <input v-model="hideBranding" type="checkbox" class="size-4" />
            <span>{{ $t('CUSTOM_AI_ASSISTANT.BRANDING.HIDE_LABEL') }}</span>
          </label>
          <div>
            <Button
              :label="$t('CUSTOM_AI_ASSISTANT.SAVE')"
              size="sm"
              :is-loading="savingBranding"
              @click="saveBranding"
            />
          </div>
        </section>

        <section :class="SECTION_CLASS">
          <h2 class="text-heading-2 text-n-slate-12">
            {{ $t('CUSTOM_AI_ASSISTANT.SETTINGS.TITLE') }}
          </h2>
          <p
            class="text-body-main"
            :class="aiConfigured ? 'text-n-teal-10' : 'text-n-ruby-9'"
          >
            {{
              aiConfigured
                ? $t('CUSTOM_AI_ASSISTANT.SETTINGS.AI_CONFIGURED')
                : $t('CUSTOM_AI_ASSISTANT.SETTINGS.AI_NOT_CONFIGURED', {
                    provider: currentProvider?.name || '',
                    env: currentProvider?.api_key_env || '',
                  })
            }}
          </p>

          <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <div class="flex flex-col gap-1">
              <label :class="LABEL_CLASS">
                {{ $t('CUSTOM_AI_ASSISTANT.SETTINGS.PROVIDER_LABEL') }}
              </label>
              <select
                v-model="settings.provider"
                :class="SELECT_CLASS"
                @change="onProviderChange"
              >
                <option
                  v-for="provider in settings.providers"
                  :key="provider.id"
                  :value="provider.id"
                >
                  {{ provider.name }}
                </option>
              </select>
            </div>
            <div class="flex flex-col gap-1">
              <label :class="LABEL_CLASS">
                {{ $t('CUSTOM_AI_ASSISTANT.SETTINGS.MODEL_LABEL') }}
              </label>
              <select v-model="settings.model" :class="SELECT_CLASS">
                <option value="">
                  {{
                    $t('CUSTOM_AI_ASSISTANT.SETTINGS.MODEL_DEFAULT', {
                      model: currentProvider?.default_model || '',
                    })
                  }}
                </option>
                <option
                  v-for="model in currentProvider?.models || []"
                  :key="model"
                  :value="model"
                >
                  {{ model }}
                </option>
              </select>
            </div>
          </div>

          <label class="flex items-center gap-2 text-body-main text-n-slate-12">
            <input
              v-model="settings.enabled"
              type="checkbox"
              class="size-4"
            />
            <span>{{ $t('CUSTOM_AI_ASSISTANT.SETTINGS.ENABLED_LABEL') }}</span>
          </label>
          <p class="text-body-main text-n-slate-11">
            {{ $t('CUSTOM_AI_ASSISTANT.SETTINGS.ENABLED_HINT') }}
          </p>
          <div class="flex flex-col gap-1">
            <label :class="LABEL_CLASS">
              {{ $t('CUSTOM_AI_ASSISTANT.SETTINGS.INSTRUCTIONS_LABEL') }}
            </label>
            <textarea
              v-model="settings.instructions"
              rows="5"
              :class="TEXTAREA_CLASS"
              :placeholder="
                $t('CUSTOM_AI_ASSISTANT.SETTINGS.INSTRUCTIONS_PLACEHOLDER')
              "
            />
          </div>

          <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <Input
              v-model="settings.max_replies_per_conversation"
              type="number"
              min="1"
              max="50"
              :label="$t('CUSTOM_AI_ASSISTANT.SETTINGS.MAX_REPLIES_LABEL')"
            />
            <Input
              v-model="settings.daily_reply_limit"
              type="number"
              min="1"
              :label="$t('CUSTOM_AI_ASSISTANT.SETTINGS.DAILY_LIMIT_LABEL')"
            />
          </div>

          <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <Input
              v-model="settings.handoff_label"
              type="text"
              :label="$t('CUSTOM_AI_ASSISTANT.SETTINGS.HANDOFF_LABEL')"
              :placeholder="
                $t('CUSTOM_AI_ASSISTANT.SETTINGS.HANDOFF_PLACEHOLDER')
              "
            />
            <div class="flex flex-col gap-1">
              <label :class="LABEL_CLASS">
                {{ $t('CUSTOM_AI_ASSISTANT.SETTINGS.HANDOFF_TEAM_LABEL') }}
              </label>
              <select v-model="settings.handoff_team_id" :class="SELECT_CLASS">
                <option :value="null">
                  {{ $t('CUSTOM_AI_ASSISTANT.SETTINGS.NO_TEAM') }}
                </option>
                <option v-for="team in teams" :key="team.id" :value="team.id">
                  {{ team.name }}
                </option>
              </select>
            </div>
          </div>

          <div class="flex flex-col gap-2">
            <span :class="LABEL_CLASS">
              {{ $t('CUSTOM_AI_ASSISTANT.SETTINGS.INBOXES_LABEL') }}
            </span>
            <p v-if="!inboxes.length" class="text-body-main text-n-slate-11">
              {{ $t('CUSTOM_AI_ASSISTANT.SETTINGS.INBOXES_EMPTY') }}
            </p>
            <label
              v-for="inbox in inboxes"
              :key="inbox.id"
              class="flex items-center gap-2 text-body-main text-n-slate-12"
            >
              <input
                type="checkbox"
                class="size-4"
                :checked="settings.inbox_ids.includes(inbox.id)"
                @change="toggleInbox(inbox.id)"
              />
              <span>{{ inbox.name }}</span>
            </label>
          </div>

          <div>
            <Button
              :label="$t('CUSTOM_AI_ASSISTANT.SAVE')"
              size="sm"
              :is-loading="savingSettings"
              @click="saveSettings"
            />
          </div>
        </section>

        <section :class="SECTION_CLASS">
          <div class="flex flex-col gap-1">
            <h2 class="text-heading-2 text-n-slate-12">
              {{ $t('CUSTOM_AI_ASSISTANT.KNOWLEDGE.TITLE') }}
            </h2>
            <p class="text-body-main text-n-slate-11">
              {{ $t('CUSTOM_AI_ASSISTANT.KNOWLEDGE.DESCRIPTION') }}
            </p>
          </div>

          <p v-if="!entries.length" class="text-body-main text-n-slate-11">
            {{ $t('CUSTOM_AI_ASSISTANT.KNOWLEDGE.EMPTY') }}
          </p>
          <div
            v-for="entry in entries"
            :key="entry.id"
            class="flex items-start justify-between gap-3 rounded-lg border border-n-weak p-3"
          >
            <div class="flex flex-col gap-1 min-w-0">
              <span class="text-body-main font-medium text-n-slate-12">
                {{ entry.title }}
              </span>
              <span class="text-body-main text-n-slate-11 whitespace-pre-wrap">
                {{ entry.content }}
              </span>
            </div>
            <div class="flex gap-2 flex-shrink-0">
              <Button
                :label="$t('CUSTOM_AI_ASSISTANT.KNOWLEDGE.EDIT')"
                size="xs"
                slate
                @click="editEntry(entry)"
              />
              <Button
                :label="$t('CUSTOM_AI_ASSISTANT.KNOWLEDGE.DELETE')"
                size="xs"
                ruby
                @click="deleteEntry(entry)"
              />
            </div>
          </div>

          <div class="flex flex-col gap-1">
            <label :class="LABEL_CLASS">
              {{ $t('CUSTOM_AI_ASSISTANT.KNOWLEDGE.TITLE_LABEL') }}
            </label>
            <input
              v-model="entryForm.title"
              type="text"
              :class="SELECT_CLASS"
              :placeholder="
                $t('CUSTOM_AI_ASSISTANT.KNOWLEDGE.TITLE_PLACEHOLDER')
              "
            />
          </div>
          <div class="flex flex-col gap-1">
            <label :class="LABEL_CLASS">
              {{ $t('CUSTOM_AI_ASSISTANT.KNOWLEDGE.CONTENT_LABEL') }}
            </label>
            <textarea
              v-model="entryForm.content"
              rows="4"
              :class="TEXTAREA_CLASS"
              :placeholder="
                $t('CUSTOM_AI_ASSISTANT.KNOWLEDGE.CONTENT_PLACEHOLDER')
              "
            />
          </div>
          <div class="flex gap-2">
            <Button
              :label="
                entryForm.id
                  ? $t('CUSTOM_AI_ASSISTANT.KNOWLEDGE.UPDATE')
                  : $t('CUSTOM_AI_ASSISTANT.KNOWLEDGE.ADD')
              "
              size="sm"
              :is-loading="savingEntry"
              @click="submitEntry"
            />
            <Button
              v-if="entryForm.id"
              :label="$t('CUSTOM_AI_ASSISTANT.KNOWLEDGE.CANCEL')"
              size="sm"
              slate
              @click="resetEntryForm"
            />
          </div>
        </section>

        <section :class="SECTION_CLASS">
          <div class="flex flex-col gap-1">
            <h2 class="text-heading-2 text-n-slate-12">
              {{ $t('CUSTOM_AI_ASSISTANT.TEST.TITLE') }}
            </h2>
            <p class="text-body-main text-n-slate-11">
              {{ $t('CUSTOM_AI_ASSISTANT.TEST.DESCRIPTION') }}
            </p>
          </div>
          <textarea
            v-model="testQuestion"
            rows="3"
            :class="TEXTAREA_CLASS"
            :placeholder="$t('CUSTOM_AI_ASSISTANT.TEST.PLACEHOLDER')"
          />
          <div>
            <Button
              :label="$t('CUSTOM_AI_ASSISTANT.TEST.BUTTON')"
              size="sm"
              :is-loading="testing"
              @click="runTest"
            />
          </div>
          <p v-if="testError" class="text-body-main text-n-ruby-9">
            {{ testError }}
          </p>
          <div
            v-if="testResult"
            class="flex flex-col gap-1 rounded-lg border border-n-weak p-3"
          >
            <span
              v-if="testResult.action === 'handoff'"
              class="text-body-main font-medium text-n-amber-11"
            >
              {{ $t('CUSTOM_AI_ASSISTANT.TEST.HANDOFF') }}
            </span>
            <span v-else class="text-body-main font-medium text-n-slate-12">
              {{ $t('CUSTOM_AI_ASSISTANT.TEST.REPLY') }}
            </span>
            <p
              v-if="testResult.action === 'reply'"
              class="text-body-main text-n-slate-12 whitespace-pre-wrap"
            >
              {{ testResult.reply }}
            </p>
            <p v-else class="text-body-main text-n-slate-11">
              {{ $t('CUSTOM_AI_ASSISTANT.TEST.REASON') }}:
              {{ testResult.reason }}
            </p>
          </div>
        </section>
      </div>
    </template>
  </SettingsLayout>
</template>
