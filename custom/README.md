# Custom extension folder

All fork changes live under `custom/`. Upstream Chatwoot code is not changed, except for a few small hook lines listed below. Keep them when you pull upstream updates.

## What it adds

1. **Free branding toggle**: hides "Powered by Chatwoot" in the website widget and the help center footer when an account admin turns it on in **Settings → AI Assistant**.
2. **Independent AI assistant (MVP)**:
   - replies to new website widget messages using your instructions and your knowledge
   - uses manual knowledge entries and published help center articles (keyword match)
   - works with OpenAI, Google Gemini, and NVIDIA Nemotron through their OpenAI-compatible chat endpoints
   - lets each account select its provider and model in **Settings → AI Assistant**
   - answers with a bot sender (`AgentBot`), so replies show in the inbox and widget
   - hands off to a human when the model cannot answer, or when a human is assigned or has replied
   - caps replies per conversation and per day
   - settings page with assistant toggle, provider/model, inbox selection, instructions, handoff label/team, knowledge entries, and a test box
   - Agent-assist button in the conversation reply box is not included yet.

No code from `enterprise/` is used or copied. OpenAI models are chosen through the main `config/llm.yml` plus `Llm::FeatureRouter`. Provider defaults and model lists for OpenAI, Gemini, and NVIDIA live in `custom/config/llm.yml`.
3. **Payment and paid-feature stripping (main app and Super Admin)**:
   - removes Billing, Captain, Copilot, SLA, Audit Logs, Custom Roles, and paid report/settings entries from the dashboard menu
   - blocks their routes and redirects direct URLs to the home page
   - removes the payment pending banner, upgrade page, help center upgrade page, and paywall modal
   - removes enterprise/paid feature cards and billing/plan/upgrade sections from **Super Admin → Settings**
   - `custom/strip_paid_ui.sh` empties all paywall, trial, and billing Vue components during the build
   - the customer Stripe integration (viewing a contact's Stripe payments) is not Chatwoot billing and stays in place
4. **Your Chat branding and logo**:
   - overrides `INSTALLATION_NAME`, `BRAND_NAME`, `BRAND_URL`, `WIDGET_BRAND_URL`, `TERMS_URL`, `PRIVACY_URL`, `LOGO`, `LOGO_DARK`, `LOGO_THUMBNAIL`, and `DISPLAY_MANIFEST` in `GlobalConfig`, so existing and fresh databases use the fork brand without editing upstream config or running a database update
   - logo files live in `custom/brand-assets/` and are copied over `public/brand-assets/` during the Docker build; upstream tracked assets are unchanged
   - Super Admin brand and standalone views are overridden in `custom/app/views/super_admin/application/`
   - fresh deployments show the onboarding form even when the Redis onboarding key set by `db:seed` is missing (for example after Redis data is cleared), as long as the database has no users
5. **Super Admin forms behind an HTTPS proxy**: in production, Rails assumes the reverse proxy ended TLS, so `request.base_url` uses `https://` even when Cloudflare connects to the origin over HTTP. Without this, Super Admin form posts fail with 422 (`InvalidAuthenticityToken`) because Rails sees `http://` while the browser sends an `https://` origin. Keep `FORCE_SSL=false` behind Cloudflare Flexible SSL to avoid redirect loops. Set `ASSUME_SSL=false` only for a plain-HTTP production site.
6. **Account feature toggles in Super Admin**: the CE build removes `enterprise/`, which also removes the account features field. The custom dashboard extension adds free account feature checkboxes to the Super Admin account edit form and a Features tab on the account page. Paid and enterprise features stay hidden.

## Branding settings

Defaults are in `custom/config/branding.yml`. Override any of them in `.env` with the same name:

```bash
INSTALLATION_NAME=Your Chat
BRAND_NAME=Your Chat
BRAND_URL=https://github.com/Your-Web-Page/your-chat
WIDGET_BRAND_URL=https://github.com/Your-Web-Page/your-chat
TERMS_URL=https://github.com/Your-Web-Page/your-chat
PRIVACY_URL=https://github.com/Your-Web-Page/your-chat
LOGO=/brand-assets/logo.svg
LOGO_DARK=/brand-assets/logo_dark.svg
LOGO_THUMBNAIL=/brand-assets/logo_thumbnail.svg
DISPLAY_MANIFEST=false
```

Replace the three SVG files in `custom/brand-assets/` to use your own logo. No database runner or Super Admin Enterprise branding page is needed.

## Core hook lines (keep on fork updates)

- `config/application.rb`: loads `custom/config/load.rb` at the end of the file.
- `vite.shared.ts`: adds the `custom` alias for `custom/frontend`.
- `app/javascript/entrypoints/dashboard.js`: imports `custom/ai_assistant/index.js` (which also loads `custom/frontend/paid_strip/index.js`).
- `app/javascript/dashboard/components-next/sidebar/Sidebar.vue`: adds the "AI Assistant" settings menu item, filters paid menu entries, and removes the sidebar trial card.
- `app/javascript/dashboard/App.vue`: removes the payment pending banner.
- `app/javascript/dashboard/routes/dashboard/Dashboard.vue`: disables the upgrade page.
- `app/javascript/dashboard/routes/dashboard/settings/components/BasePaywallModal.vue`: replaces the paywall modal with an empty component.
- `app/javascript/dashboard/routes/dashboard/helpcenter/pages/HelpCenterPageRouteView.vue`: removes the help center upgrade page fallback.
- `.github/workflows/ci.yml`: the only workflow. On push to `develop` or `main`, it runs tests and the amd64 CE image build in parallel, then creates a release tag if every job passes.

Everything else is in `custom/`:

- `custom/config/load.rb`: adds `custom/app/*`, `custom/lib`, `custom/db/migrate`, and loads `custom/config/initializers/*.rb`.
- `custom/config/llm.yml` and `custom/config/initializers/01_llm_models.rb`: adds the `ai_assistant` feature to `Llm::Models` without editing `config/llm.yml`, and defines the AI provider presets.
- `custom/config/initializers/02_routes.rb`: adds `/api/v1/accounts/:account_id/custom_ai/*` routes.
- `custom/config/initializers/04_branding.rb`, `custom/lib/custom/branding.rb`, `custom/lib/custom/branding_extension.rb`, `custom/config/branding.yml`: overrides branding values from env/defaults.
- `custom/config/initializers/05_assume_ssl.rb`: makes Rails assume HTTPS in production (disable with `ASSUME_SSL=false`), so Super Admin form posts pass the CSRF origin check behind Cloudflare/Dokploy/Traefik.
- `custom/config/initializers/06_onboarding.rb`, `custom/lib/custom/installation_onboarding.rb`, `custom/lib/custom/dashboard_onboarding_extension.rb`, `custom/lib/custom/onboarding_controller_extension.rb`: show onboarding on fresh databases even when the Redis key is missing.
- `custom/brand-assets/`: default logo, dark logo, and thumbnail SVG files. `docker/Dockerfile` copies them over `public/brand-assets/` in the app build.
- `custom/app/views/super_admin/application/`: Super Admin brand and standalone login views using the fork brand.
- `custom/lib/tasks/custom_db.rake`: runs pending migrations before Rails 8's `db:seed` pending check. This lets `bundle exec rails db:chatwoot_prepare` work on a fresh database with the custom migrations.
- `custom/app/models/custom/account.rb` and `message.rb`: extend `Account` and `Message` through the existing `prepend_mod_with` extension points.
- `custom/app/services/custom/ai_assistant/`: reply service, prompt builder, knowledge search, chat completion, enqueue trigger.
- `custom/app/controllers/api/v1/accounts/custom_ai/`: settings, branding, knowledge entries, test message APIs.
- `custom/frontend/ai_assistant/`: dashboard settings page and its English strings.
- `custom/db/migrate/`: custom extension tables plus provider/model columns.
- `custom/spec/`: RSpec tests for the fork features.
- `custom/app/views/super_admin/settings/show.html.erb`: trimmed Super Admin settings view without billing, plan, upgrade, or locked feature sections.
- `custom/lib/custom/super_admin_features_extension.rb` and `custom/config/initializers/03_strip_paid_ui.rb`: filters enterprise and paid feature cards from Super Admin settings.
- `custom/lib/custom/account_dashboard_extension.rb`, `custom/config/initializers/07_account_features.rb`, `custom/app/fields/custom/account_features_field.rb`, and `custom/app/views/fields/account_features_field/`: add free account feature toggles to Super Admin account pages in the CE build.
- `custom/frontend/paid_strip/`: sidebar menu filter and router guard for paid routes.
- `custom/strip_paid_ui.sh`: build-time script that empties payment, trial, and billing Vue components and Super Admin upgrade buttons.

## Docker images and releases

`.github/workflows/ci.yml` runs on every push to `develop` or `main`:

- it runs backend lint, frontend lint, frontend tests, and the 16-shard backend test matrix
- it builds and pushes an amd64 dependency image `ghcr.io/your-web-page/your-chat:deps` (also tagged `deps-<commit>`) when `Gemfile`, `Gemfile.lock`, `package.json`, or `pnpm-lock.yaml` change, and reuses it when they do not change; run the workflow manually to force a dependency rebuild
- it builds and pushes an amd64 CE image to `ghcr.io/your-web-page/your-chat:develop-ce` and `:latest-ce` from that dependency image, so `bundle install` and `pnpm i` are skipped on normal app builds
- it uses GitHub Actions caching for Bundler, pnpm, and Docker Buildx layers
- after all tests and the image build pass, it creates and pushes an annotated release tag `v<run_number>` (for example `v1`)

Local Docker builds without `DEPS_IMAGE` still build the dependencies from `docker/Dockerfile`. If the repository package is private, log in with `docker login ghcr.io` before pulling. If an external webhook must receive the tag event from a non-`GITHUB_TOKEN` actor, use a personal access token secret for the tag push. The old enterprise publish workflow and other upstream workflows are removed; only `ci.yml` remains.

## Payment/upgrade strip in your build

The CI build runs `custom/strip_paid_ui.sh` after `rm -rf enterprise`. If you use another build pipeline, run it in the build copy after removing `enterprise/` and before building frontend assets:

```bash
rm -rf enterprise spec/enterprise
sh custom/strip_paid_ui.sh
```

The script changes only the build copy; keep the tracked files clean. The runtime hooks in `custom/` hide paid menus, routes, the upgrade page, the payment banner, paywall modals, and Super Admin paid cards even in development. Build-time script is needed to empty inline trial callouts and billing components from the bundle.

## Setup

1. Install dependencies as usual (`bundle install && pnpm install`).
2. Run the custom migrations: `bundle exec rails db:migrate` (two files in `custom/db/migrate/`). Production's `bundle exec rails db:chatwoot_prepare` also applies them automatically on a fresh or existing database.
3. Add an API key to `.env` (or the environment) for the provider you want:

   ```bash
   # OpenAI
   OPENAI_API_KEY=sk-...

   # Google Gemini (you can also use GOOGLE_API_KEY)
   GEMINI_API_KEY=...

   # NVIDIA Nemotron (from build.nvidia.com; NVIDIA_NIM_API_KEY also works)
   NVIDIA_API_KEY=nvapi-...
   ```

   Optional overrides:
   - `OPENAI_BASE_URL`, `GEMINI_BASE_URL`, `NVIDIA_BASE_URL` for a custom endpoint.
   - Installation configs `CUSTOM_AI_API_KEY`, `CUSTOM_AI_GEMINI_API_KEY`, `CUSTOM_AI_NVIDIA_API_KEY` and matching `*_BASE_URL` names.

   Default base URLs:
   - OpenAI: `https://api.openai.com/v1`
   - Gemini: `https://generativelanguage.googleapis.com/v1beta/openai`
   - NVIDIA: `https://integrate.api.nvidia.com/v1`

   Model lists per provider are in `custom/config/llm.yml`. Edit that file to add a model. Restart the app after you change provider settings in the file or env.
4. Start the app (`pnpm dev` or your normal process).
5. Open **Settings → AI Assistant** as an account administrator. Select the provider and model, turn on the assistant, select website inboxes, write instructions, add knowledge entries, and save.
6. Use the **Test** box to check answers before enabling the assistant for customers.

The assistant only replies to website widget inboxes in this version. It needs an API key for the selected provider; without a key it does not reply and the settings page shows a warning with the missing env name.

## Tests and checks

- Custom specs: `bundle exec rspec custom/spec`
- RuboCop: `bundle exec rubocop custom`
- ESLint: `pnpm exec eslint custom/frontend`
