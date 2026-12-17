# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Custom account branding', type: :model do
  let(:account) { create(:account) }

  it 'keeps Chatwoot branding on by default' do
    expect(account.feature_enabled?('disable_branding')).to be(false)
    expect(account.custom_branding_hidden?).to be(false)
  end

  it 'hides branding when the custom branding setting is on' do
    Custom::BrandingSetting.create!(account: account, hide_branding: true)

    expect(account.reload.custom_branding_hidden?).to be(true)
    expect(account.feature_enabled?('disable_branding')).to be(true)
  end

  it 'keeps branding on when the custom branding setting is off' do
    Custom::BrandingSetting.create!(account: account, hide_branding: false)

    expect(account.reload.feature_enabled?('disable_branding')).to be(false)
  end

  it 'does not change unrelated feature flags' do
    Custom::BrandingSetting.create!(account: account, hide_branding: true)

    expect(account.reload.feature_enabled?('sla')).to be(false)
  end
end
