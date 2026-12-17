# Custom extension folder

All fork changes live under `custom/`. Upstream Chatwoot code is not changed, except for 4 small hook lines listed below. Keep them when you pull upstream updates.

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

## Core hook lines (keep on fork updates)

- `config/application.rb`: loads `custom/config/load.rb` at the end of the file.
- `vite.shared.ts`: adds the `custom` alias for `custom/frontend`.
- `app/javascript/entrypoints/dashboard.js`: imports `custom/ai_assistant/index.js`.
- `app/javascript/dashboard/components-next/sidebar/Sidebar.vue`: adds the "AI Assistant" settings menu item.

Everything else is in `custom/`:

- `custom/config/load.rb`: adds `custom/app/*`, `custom/lib`, `custom/db/migrate`, and loads `custom/config/initializers/*.rb`.
- `custom/config/llm.yml` and `custom/config/initializers/01_llm_models.rb`: adds the `ai_assistant` feature to `Llm::Models` without editing `config/llm.yml`, and defines the AI provider presets.
- `custom/config/initializers/02_routes.rb`: adds `/api/v1/accounts/:account_id/custom_ai/*` routes.
- `custom/app/models/custom/account.rb` and `message.rb`: extend `Account` and `Message` through the existing `prepend_mod_with` extension points.
- `custom/app/services/custom/ai_assistant/`: reply service, prompt builder, knowledge search, chat completion, enqueue trigger.
- `custom/app/controllers/api/v1/accounts/custom_ai/`: settings, branding, knowledge entries, test message APIs.
- `custom/frontend/ai_assistant/`: dashboard settings page and its English strings.
- `custom/db/migrate/`: custom extension tables plus provider/model columns.
- `custom/spec/`: RSpec tests for the fork features.

## Setup

1. Install dependencies as usual (`bundle install && pnpm install`).
2. Run the custom migrations: `bundle exec rails db:migrate` (two files in `custom/db/migrate/`).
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
