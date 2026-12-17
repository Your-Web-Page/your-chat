# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Custom AI assistant knowledge API', type: :request do
  let(:account) { create(:account) }
  let(:admin) { create(:user, account: account, role: :administrator) }
  let(:agent) { create(:user, account: account, role: :agent) }
  let(:entries_url) { "/api/v1/accounts/#{account.id}/custom_ai/knowledge_entries" }
  let(:headers) { admin.create_new_auth_token }

  describe 'GET knowledge entries' do
    it 'returns unauthorized without authentication' do
      get entries_url, as: :json

      expect(response).to have_http_status(:unauthorized)
    end

    it 'forbids agents' do
      get entries_url, headers: agent.create_new_auth_token, as: :json

      expect(response).to have_http_status(:unauthorized)
    end

    it 'lists only entries of the current account' do
      entry = Custom::AiAssistantKnowledgeEntry.create!(account: account, title: 'Refund', content: '14 days')
      Custom::AiAssistantKnowledgeEntry.create!(account: create(:account), title: 'Other', content: 'Other account')

      get entries_url, headers: headers, as: :json

      expect(response).to have_http_status(:success)
      expect(response.parsed_body['payload'].pluck('id')).to eq([entry.id])
    end
  end

  describe 'POST knowledge entries' do
    it 'creates an entry' do
      expect do
        post entries_url, params: { title: 'Refund policy', content: 'Refunds take 14 days.' }, headers: headers, as: :json
      end.to change(Custom::AiAssistantKnowledgeEntry, :count).by(1)

      expect(response).to have_http_status(:created)
      body = response.parsed_body
      expect(body['title']).to eq('Refund policy')
      expect(body['content']).to eq('Refunds take 14 days.')
    end

    it 'rejects an empty entry' do
      expect do
        post entries_url, params: { title: '', content: '' }, headers: headers, as: :json
      end.not_to change(Custom::AiAssistantKnowledgeEntry, :count)

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it 'forbids agents' do
      post entries_url, params: { title: 'Refund', content: '14 days' },
                        headers: agent.create_new_auth_token, as: :json

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe 'PATCH and DELETE knowledge entries' do
    let!(:entry) do
      Custom::AiAssistantKnowledgeEntry.create!(account: account, title: 'Refund', content: 'Old content')
    end

    it 'updates an entry' do
      patch "#{entries_url}/#{entry.id}", params: { title: 'Refund v2', content: 'New content' },
                                         headers: headers, as: :json

      expect(response).to have_http_status(:success)
      expect(entry.reload.title).to eq('Refund v2')
      expect(entry.reload.content).to eq('New content')
    end

    it 'deletes an entry' do
      expect do
        delete "#{entries_url}/#{entry.id}", headers: headers, as: :json
      end.to change(Custom::AiAssistantKnowledgeEntry, :count).by(-1)

      expect(response).to have_http_status(:ok)
    end

    it 'cannot change an entry of another account' do
      foreign_entry = Custom::AiAssistantKnowledgeEntry.create!(
        account: create(:account), title: 'Foreign', content: 'Foreign content'
      )

      patch "#{entries_url}/#{foreign_entry.id}", params: { title: 'Changed' }, headers: headers, as: :json

      expect(response).to have_http_status(:not_found)
      expect(foreign_entry.reload.title).to eq('Foreign')
    end
  end
end
