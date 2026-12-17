<script setup>
defineProps({
  featurePrefix: {
    type: String,
    required: true,
  },
  i18nKey: {
    type: String,
    required: true,
  },
  isOnChatwootCloud: {
    type: Boolean,
    default: false,
  },
  isSuperAdmin: {
    type: Boolean,
    default: false,
  },
});
</script>

<template>
  <div
    class="hidden"
    aria-hidden="true"
    :data-feature-prefix="featurePrefix"
    :data-i18n-key="i18nKey"
    :data-chatwoot-cloud="isOnChatwootCloud"
    :data-super-admin="isSuperAdmin"
  />
</template>
