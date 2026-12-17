# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Custom AI assistant settings API', type: :request do
  let(:account) { create(:account) }
  let(:admin) { create(:user, account: account, role: :administrator) }
  let(:agent) { create(:user, account: account, role: :agent) }
  let(:inbox) { create(:inbox, account: account) }
  let(:team) { create(:team, account: account) }
  let(:settings_url) { "/api/v1/accounts/#{account.id}/custom_ai/settings" }

  describe 'GET settings' do
    it 'returns unauthorized without authentication' do
      get settings_url, as: :json

      expect(response).to have_http_status(:unauthorized)
    end

    it 'forbids agents' do
      get settings_url, headers: agent.create_new_auth_token, as: :json

      expect(response).to have_http_status(:unauthorized)
    end

    it 'returns default settings for an administrator' do
      get settings_url, headers: admin.create_new_auth_token, as: :json

      expect(response).to have_http_status(:success)
      body = response.parsed_body
      expect(body['enabled']).to be(false)
      expect(body['instructions']).to eq('')
      expect(body['max_replies_per_conversation']).to eq(5)
      expect(body['daily_reply_limit']).to eq(200)
      expect(body['inbox_ids']).to eq([])
      expect(body['provider']).to eq('openai')
      expect(body['model']).to eq('')
      expect(body['providers'].map { |provider| provider['id'] }).to eq(%w[openai gemini nvidia])
    end
  end

  describe 'PATCH settings' do
    it 'forbids agents' do
      patch settings_url, params: { enabled: true }, headers: agent.create_new_auth_token, as: :json

      expect(response).to have_http_status(:unauthorized)
      expect(Custom::AiAssistantSetting.where(account_id: account.id)).to be_empty
    end

    it 'saves settings and selected inboxes' do
      patch settings_url,
            params: {
              enabled: true,
              provider: 'gemini',
              model: 'gemini-4-carbon',
              instructions: 'Be kind and brief.',
              max_replies_per_conversation: 3,
              daily_reply_limit: 50,
              handoff_label: 'needs-human',
              handoff_team_id: team.id,
              inbox_ids: [inbox.id]
            },
            headers: admin.create_new_auth_token,
            as: :json

      expect(response).to have_http_status(:success)
      setting = Custom::AiAssistantSetting.find_by!(account_id: account.id)
      expect(setting.enabled?).to be(true)
      expect(setting.provider).to eq('gemini')
      expect(setting.model).to eq('gemini-4-carbon')
      expect(setting.instructions).to eq('Be kind and brief.')
      expect(setting.max_replies_per_conversation).to eq(3)
      expect(setting.daily_reply_limit).to eq(50)
      expect(setting.handoff_label).to eq('needs-human')
      expect(setting.handoff_team_id).to eq(team.id)
      expect(Custom::AiAssistantInbox.where(account_id: account.id).pluck(:inbox_id)).to eq([inbox.id])
      expect(response.parsed_body['inbox_ids']).to eq([inbox.id])
    end

    it 'replaces selected inboxes on later updates' do
      other_inbox = create(:inbox, account: account)
      Custom::AiAssistantInbox.create!(account: account, inbox_id: inbox.id)

      patch settings_url, params: { inbox_ids: [other_inbox.id] },
                          headers: admin.create_new_auth_token, as: :json

      expect(response).to have_http_status(:success)
      expect(Custom::AiAssistantInbox.where(account_id: account.id).pluck(:inbox_id)).to eq([other_inbox.id])
    end

    it 'rejects an inbox from another account' do
      foreign_inbox = create(:inbox)

      patch settings_url, params: { inbox_ids: [foreign_inbox.id] },
                          headers: admin.create_new_auth_token, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      expect(Custom::AiAssistantInbox.where(account_id: account.id)).to be_empty
    end

    it 'rejects a team from another account' do
      foreign_team = create(:team)

      patch settings_url, params: { handoff_team_id: foreign_team.id },
                          headers: admin.create_new_auth_token, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it 'rejects a provider that is not supported' do
      patch settings_url, params: { provider: 'unknown', model: '' },
                          headers: admin.create_new_auth_token, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it 'rejects a model that does not belong to the provider' do
      patch settings_url, params: { provider: 'nvidia', model: 'gemini-4-carbon' },
                          headers: admin.create_new_auth_token, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it 'rejects out of range limits' do
      patch settings_url, params: { max_replies_per_conversation: 0 },
                          headers: admin.create_new_auth_token, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end
end
