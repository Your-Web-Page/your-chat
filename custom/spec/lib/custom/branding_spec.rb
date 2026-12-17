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
end

RSpec.describe Custom::BrandingExtension do
  let(:config_host_class) do
    Class.new do
      def get(*keys)
        keys.index_with('Chatwoot').with_indifferent_access
      end

      def get_value(_key)
        'Chatwoot'
      end
    end
  end

  it 'overrides branding values when prepended to a config object' do
    config_host_class.prepend(described_class)
    host = config_host_class.new

    expect(host.get_value('INSTALLATION_NAME')).to eq('Your Chat')
    expect(host.get('BRAND_NAME')['BRAND_NAME']).to eq('Your Chat')
  end
end
