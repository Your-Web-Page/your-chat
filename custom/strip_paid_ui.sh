#!/usr/bin/env sh
# Removes payment, upgrade, trial, and billing screens from the dashboard build.
# Run after removing enterprise/ and before building frontend assets.
set -eu

EMPTY_VUE='<template><div /></template>'

empty_file() {
  if [ -f "$1" ]; then
    printf '%s\n' "$EMPTY_VUE" > "$1"
  fi
}

# Replace all paywall components with empty components.
find app/javascript/dashboard -iname '*paywall*.vue' -type f | while IFS= read -r file; do
  empty_file "$file"
done

for file in \
  app/javascript/dashboard/components-next/paywall/TrialCardCallout.vue \
  app/javascript/dashboard/components-next/paywall/TrialPaywall.vue \
  app/javascript/dashboard/components/app/PaymentPendingBanner.vue \
  app/javascript/dashboard/routes/dashboard/upgrade/UpgradePage.vue \
  app/javascript/dashboard/routes/dashboard/helpcenter/components/UpgradePage.vue \
  app/javascript/dashboard/components-next/sidebar/SidebarTrialCard.vue \
  app/javascript/dashboard/components-next/captain/pageComponents/response/LimitBanner.vue \
  app/javascript/dashboard/components-next/captain/pageComponents/document/LimitBanner.vue \
  app/javascript/dashboard/routes/dashboard/settings/billing/Index.vue \
  app/javascript/dashboard/routes/dashboard/settings/billing/ProviderIndex.vue \
  app/javascript/dashboard/routes/dashboard/settings/billing/ShopifyBilling.vue \
  app/javascript/dashboard/routes/dashboard/settings/billing/components/PurchaseCreditsModal.vue
do
  empty_file "$file"
done

# Remove super admin upgrade buttons.
for file in \
  app/views/super_admin/settings/_upgrade_button_community.html.erb \
  app/views/super_admin/settings/_upgrade_button_enterprise.html.erb
do
  if [ -f "$file" ]; then
    : > "$file"
  fi
done
