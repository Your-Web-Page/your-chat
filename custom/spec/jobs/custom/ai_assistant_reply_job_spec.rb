# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Custom::AiAssistantReplyJob, type: :job do
  let(:message) { create(:message) }

  it 'runs the reply service for the message' do
    service = instance_double(Custom::AiAssistant::ReplyService)
    allow(Custom::AiAssistant::ReplyService).to receive(:new).with(message: message).and_return(service)
    expect(service).to receive(:perform)

    described_class.perform_now(message.id)
  end

  it 'does nothing when the message no longer exists' do
    expect { described_class.perform_now(-1) }.not_to raise_error
  end
end
