# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Custom::Branding do
  before { described_class.reset! }
  after { described_class.reset! }

  it 'uses Your Chat defaults' do
    values = described_class.values
    expect(values['INSTALLATION_NAME']).to eq('Your Chat')
    expect(values['BRAND_NAME']).to eq('Your Chat')
    expect(values['LOGO']).to eq('/brand-assets/logo.svg')
    expect(values['DISPLAY_MANIFEST']).to be(false)
  end

  it 'uses environment overrides' do
    with_modified_env(INSTALLATION_NAME: 'Custom Name', DISPLAY_MANIFEST: 'true') do
      expect(described_class.values['INSTALLATION_NAME']).to eq('Custom Name')
      expect(described_class.values['DISPLAY_MANIFEST']).to be(true)
    end
  end

  it 'overrides GlobalConfig branding values' do
    expect(GlobalConfig.get_value('INSTALLATION_NAME')).to eq('Your Chat')
    expect(GlobalConfig.get('BRAND_NAME', 'BRAND_URL')['BRAND_NAME']).to eq('Your Chat')
  end
end
