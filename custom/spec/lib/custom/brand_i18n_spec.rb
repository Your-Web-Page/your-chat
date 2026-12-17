# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Custom::BrandI18n do
  it 'replaces the brand in translated text' do
    expect(described_class.localize('Welcome to Chatwoot')).to eq('Welcome to Your Chat')
  end

  it 'keeps possessive wording natural' do
    expect(described_class.localize('Your Chatwoot account is ready')).to eq('Your Chat account is ready')
  end

  it 'leaves URLs and header names alone' do
    text = 'Use app.chatwoot.com and check the X-Chatwoot-Client-Version header.'

    expect(described_class.localize(text)).to eq(text)
  end

  it 'localizes nested arrays and hashes' do
    value = { title: 'Chatwoot', items: ['Hello from Chatwoot'] }

    expect(described_class.localize(value)).to eq(
      title: 'Your Chat',
      items: ['Hello from Your Chat']
    )
  end
end
