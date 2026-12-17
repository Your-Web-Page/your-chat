# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Custom::AiAssistantSetting, type: :model do
  let(:account) { create(:account) }

  it 'uses default limits' do
    setting = described_class.create!(account: account)

    expect(setting.enabled?).to be(false)
    expect(setting.max_replies_per_conversation).to eq(5)
    expect(setting.daily_reply_limit).to eq(200)
  end

  it 'rejects limits outside the allowed range' do
    setting = described_class.new(account: account, max_replies_per_conversation: 0, daily_reply_limit: 0)

    expect(setting).not_to be_valid
    expect(setting.errors[:max_replies_per_conversation]).to be_present
    expect(setting.errors[:daily_reply_limit]).to be_present
  end

  it 'rejects a handoff team from another account' do
    foreign_team = create(:team)
    setting = described_class.new(account: account, handoff_team_id: foreign_team.id)

    expect(setting).not_to be_valid
    expect(setting.errors[:handoff_team_id]).to be_present
  end

  it 'accepts a handoff team from the same account' do
    team = create(:team, account: account)
    setting = described_class.new(account: account, handoff_team_id: team.id)

    expect(setting).to be_valid
  end

  it 'uses OpenAI with the default model by default' do
    setting = described_class.create!(account: account)

    expect(setting.provider).to eq('openai')
    expect(setting.model).to be_nil
  end

  it 'accepts Gemini and NVIDIA Nemotron providers with their models' do
    gemini = described_class.new(account: account, provider: 'gemini', model: 'gemini-4-carbon')
    nvidia = described_class.new(account: account, provider: 'nvidia', model: 'nvidia/nemotron-3-ultra-550b-a55b')

    expect(gemini).to be_valid
    expect(nvidia).to be_valid
  end

  it 'rejects an unknown provider' do
    setting = described_class.new(account: account, provider: 'unknown')

    expect(setting).not_to be_valid
    expect(setting.errors[:provider]).to be_present
  end

  it 'rejects a model that belongs to another provider' do
    setting = described_class.new(account: account, provider: 'gemini', model: 'nvidia/nemotron-3-ultra-550b-a55b')

    expect(setting).not_to be_valid
    expect(setting.errors[:model]).to be_present
  end
end
