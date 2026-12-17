# frozen_string_literal: true

require 'rails_helper'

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
