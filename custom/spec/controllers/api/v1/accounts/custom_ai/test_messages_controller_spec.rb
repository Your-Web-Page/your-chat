# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Custom AI assistant test API', type: :request do
  let(:account) { create(:account) }
  let(:admin) { create(:user, account: account, role: :administrator) }
  let(:agent) { create(:user, account: account, role: :agent) }
  let(:test_url) { "/api/v1/accounts/#{account.id}/custom_ai/test_messages" }
  let(:completion) { instance_double(Custom::AiAssistant::ChatCompletionService) }

  before do
    allow(Custom::AiAssistant::ChatCompletionService).to receive(:new).and_return(completion)
  end

  it 'forbids agents' do
    post test_url, params: { question: 'How long is shipping?' }, headers: agent.create_new_auth_token, as: :json

    expect(response).to have_http_status(:unauthorized)
  end

  it 'rejects an empty question' do
    post test_url, params: { question: '' }, headers: admin.create_new_auth_token, as: :json

    expect(response).to have_http_status(:unprocessable_entity)
  end

  it 'returns the assistant reply without creating a message' do
    allow(completion).to receive(:complete).and_return({ 'action' => 'reply', 'message' => 'Shipping takes 2 days.' })

    expect do
      post test_url, params: { question: 'How long is shipping?' }, headers: admin.create_new_auth_token, as: :json
    end.not_to change(Message, :count)

    expect(response).to have_http_status(:success)
    expect(response.parsed_body['action']).to eq('reply')
    expect(response.parsed_body['reply']).to eq('Shipping takes 2 days.')
  end

  it 'returns a handoff answer' do
    allow(completion).to receive(:complete).and_return({ 'action' => 'handoff', 'reason' => 'Not in the knowledge.' })

    post test_url, params: { question: 'Can I talk to a human?' }, headers: admin.create_new_auth_token, as: :json

    expect(response).to have_http_status(:success)
    expect(response.parsed_body['action']).to eq('handoff')
    expect(response.parsed_body['reason']).to eq('Not in the knowledge.')
  end

  it 'passes the saved provider and model to the completion service' do
    Custom::AiAssistantSetting.create!(
      account: account, enabled: true, provider: 'nvidia', model: 'nvidia/nemotron-3-ultra-550b-a55b'
    )
    allow(completion).to receive(:complete).and_return({ 'action' => 'reply', 'message' => 'Hi.' })

    post test_url, params: { question: 'Hello?' }, headers: admin.create_new_auth_token, as: :json

    expect(Custom::AiAssistant::ChatCompletionService).to have_received(:new)
      .with(hash_including(provider: 'nvidia', model: 'nvidia/nemotron-3-ultra-550b-a55b'))
  end

  it 'returns the configuration error when the API key is missing' do
    allow(completion).to receive(:complete).and_raise(
      Custom::AiAssistant::ChatCompletionService::ConfigurationError, 'AI assistant API key is not configured.'
    )

    post test_url, params: { question: 'How long is shipping?' }, headers: admin.create_new_auth_token, as: :json

    expect(response).to have_http_status(:unprocessable_entity)
    expect(response.parsed_body['error']).to include('API key is not configured')
  end
end
