# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Custom::SuperAdminFeaturesExtension do
  it 'removes paid and enterprise features from Super Admin settings' do
    features = SuperAdmin::FeaturesHelper.available_features

    expect(features.keys).not_to include('saml', 'custom_branding', 'agent_capacity', 'audit_logs', 'voice_calls')
    expect(features.keys).not_to include('captain')
    expect(features.values).to all(include(enabled: true))
  end

  it 'keeps free settings features' do
    features = SuperAdmin::FeaturesHelper.available_features

    expect(features.keys).to include('help_center', 'live_chat', 'email', 'stripe')
  end
end
