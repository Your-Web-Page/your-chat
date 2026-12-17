# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Custom::InstallationOnboarding do
  before do
    Redis::Alfred.delete(Redis::Alfred::CHATWOOT_INSTALLATION_ONBOARDING)
  end

  after do
    Redis::Alfred.delete(Redis::Alfred::CHATWOOT_INSTALLATION_ONBOARDING)
  end

  it 'is required when the onboarding key is set' do
    Redis::Alfred.set(Redis::Alfred::CHATWOOT_INSTALLATION_ONBOARDING, true)

    expect(described_class.required?).to be(true)
  end

  it 'is required when the database has no users' do
    expect(described_class.required?).to be(true)
  end

  it 'is not required when a user exists and the key is missing' do
    create(:user)

    expect(described_class.required?).to be(false)
  end
end
