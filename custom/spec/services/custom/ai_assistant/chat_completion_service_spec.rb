# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Custom::AiAssistant::ChatCompletionService do
  let(:account) { create(:account) }
  let(:messages) { [{ role: 'user', content: 'Hello' }] }
  let(:response_body) do
    { choices: [{ message: { content: '{"action":"reply","message":"Hi there"}' } }] }
  end

  def stub_completion(url, api_key, model)
    stub_request(:post, url)
      .with(
        headers: { 'Authorization' => "Bearer #{api_key}", 'Content-Type' => 'application/json' },
        body: /"model":"#{Regexp.escape(model)}"/
      )
      .to_return(status: 200, body: response_body.to_json, headers: { 'Content-Type' => 'application/json' })
  end

  it 'uses the Gemini endpoint, key and selected model' do
    url = 'https://generativelanguage.googleapis.com/v1beta/openai/chat/completions'
    stub_completion(url, 'gemini-key', 'gemini-4-carbon')
    allow(Custom::Config).to receive(:api_key).with('gemini').and_return('gemini-key')

    result = described_class.new(account: account, messages: messages, provider: 'gemini', model: 'gemini-4-carbon').complete

    expect(result).to eq({ 'action' => 'reply', 'message' => 'Hi there' })
    expect(WebMock).to have_requested(:post, url)
  end

  it 'uses the NVIDIA endpoint and the default Nemotron model' do
    url = 'https://integrate.api.nvidia.com/v1/chat/completions'
    stub_completion(url, 'nvapi-key', 'nvidia/nemotron-3.5-lightning-30b-a3b')
    allow(Custom::Config).to receive(:api_key).with('nvidia').and_return('nvapi-key')

    result = described_class.new(account: account, messages: messages, provider: 'nvidia').complete

    expect(result).to eq({ 'action' => 'reply', 'message' => 'Hi there' })
    expect(WebMock).to have_requested(:post, url)
  end

  it 'names the missing environment variable for the selected provider' do
    allow(Custom::Config).to receive(:api_key).with('gemini').and_return(nil)

    expect { described_class.new(account: account, messages: messages, provider: 'gemini').complete }
      .to raise_error(described_class::ConfigurationError, /GEMINI_API_KEY/)
  end
end
