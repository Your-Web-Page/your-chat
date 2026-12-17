# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Custom::Config do
  it 'reads the Gemini key from the environment and lists the Gemini models' do
    with_modified_env(GEMINI_API_KEY: 'gemini-test-key', GOOGLE_API_KEY: nil, GEMINI_BASE_URL: nil) do
      expect(described_class.api_key('gemini')).to eq('gemini-test-key')
      expect(described_class.base_url('gemini')).to eq('https://generativelanguage.googleapis.com/v1beta/openai')
      expect(described_class.default_model_for('gemini')).to eq('gemini-3.8-flash')
      expect(described_class.models_for('gemini')).to include('gemini-3.8-flash', 'gemini-4-carbon')
      expect(described_class.configured?('gemini')).to be(true)
    end
  end

  it 'reads the NVIDIA key from the environment and lists the Nemotron models' do
    with_modified_env(NVIDIA_API_KEY: 'nvapi-test-key', NVIDIA_NIM_API_KEY: nil, NVIDIA_BASE_URL: nil) do
      expect(described_class.api_key('nvidia')).to eq('nvapi-test-key')
      expect(described_class.base_url('nvidia')).to eq('https://integrate.api.nvidia.com/v1')
      expect(described_class.default_model_for('nvidia')).to eq('nvidia/nemotron-3.5-lightning-30b-a3b')
      expect(described_class.models_for('nvidia')).to include('nvidia/nemotron-3-ultra-550b-a55b')
      expect(described_class.configured?('nvidia')).to be(true)
    end
  end

  it 'uses a custom base URL from the environment' do
    with_modified_env(NVIDIA_BASE_URL: 'https://nim.example.test/v1') do
      expect(described_class.base_url('nvidia')).to eq('https://nim.example.test/v1')
    end
  end

  it 'raises for an unknown provider' do
    expect { described_class.provider_definition('unknown') }
      .to raise_error(described_class::UnknownProviderError, /Unknown AI provider/)
  end
end
