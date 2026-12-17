# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Custom::AiAssistant::KnowledgeSearchService do
  let(:account) { create(:account) }
  let!(:refund_entry) do
    Custom::AiAssistantKnowledgeEntry.create!(
      account: account, title: 'Refund policy', content: 'You can request a refund within 14 days.'
    )
  end
  let!(:shipping_entry) do
    Custom::AiAssistantKnowledgeEntry.create!(
      account: account, title: 'Shipping', content: 'Orders ship in 2 days.'
    )
  end

  it 'matches knowledge entries by keywords' do
    results = described_class.new(account: account, query: 'How do I get a refund?').perform

    expect(results.map { |entry| entry[:title] }).to include('Refund policy')
    expect(results.map { |entry| entry[:title] }).not_to include('Shipping')
  end

  it 'returns nothing when the query has no useful keywords' do
    results = described_class.new(account: account, query: 'hi').perform

    expect(results).to eq([])
  end

  it 'does not return entries from another account' do
    other_account = create(:account)
    Custom::AiAssistantKnowledgeEntry.create!(
      account: other_account, title: 'Refund policy', content: 'Other account refund rules.'
    )

    results = described_class.new(account: account, query: 'refund').perform

    expect(results.map { |entry| entry[:content] }).to eq(['You can request a refund within 14 days.'])
    expect(shipping_entry).to be_present
  end
end
