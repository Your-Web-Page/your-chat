# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Custom::AiAssistant::ReplyService do
  let(:account) { create(:account) }
  let(:inbox) { create(:inbox, account: account) }
  let(:conversation) { create(:conversation, account: account, inbox: inbox) }
  let(:incoming_message) do
    create(:message, account: account, inbox: inbox, conversation: conversation, sender: conversation.contact,
                     message_type: 'incoming', content: 'How do I get a refund?')
  end
  let(:completion) { instance_double(Custom::AiAssistant::ChatCompletionService) }

  before do
    allow(Custom::AiAssistant::ChatCompletionService).to receive(:new).and_return(completion)
    allow(completion).to receive(:complete).and_return({ 'action' => 'reply', 'message' => 'You can return it in 14 days.' })
  end

  def enable_assistant(account, inbox, **attributes)
    Custom::AiAssistantSetting.create!({ account: account, enabled: true, instructions: 'Be helpful.' }.merge(attributes))
    Custom::AiAssistantInbox.create!(account: account, inbox_id: inbox.id)
  end

  def setting_for(account)
    Custom::AiAssistantSetting.find_by!(account_id: account.id)
  end

  it 'creates a bot reply and a reply log' do
    enable_assistant(account, inbox, provider: 'gemini', model: 'gemini-4-carbon')
    message = incoming_message

    expect { described_class.new(message: message).perform }
      .to(change { conversation.messages.outgoing.count }.by(1))

    reply = conversation.messages.outgoing.order(:id).last
    expect(reply.content).to eq('You can return it in 14 days.')
    expect(reply.sender).to be_a(AgentBot)
    expect(reply.private?).to be(false)
    expect(setting_for(account).agent_bot_id).to eq(reply.sender_id)
    expect(Custom::AiAssistantReplyLog.where(conversation_id: conversation.id).count).to eq(1)
    expect(Custom::AiAssistant::ChatCompletionService).to have_received(:new)
      .with(hash_including(provider: 'gemini', model: 'gemini-4-carbon'))
  end

  it 'does nothing when the assistant is disabled' do
    enable_assistant(account, inbox, enabled: false)
    message = incoming_message

    expect { described_class.new(message: message).perform }
      .not_to change(Message, :count)
    expect(completion).not_to have_received(:complete)
  end

  it 'does nothing when the inbox is not selected' do
    enable_assistant(account, inbox)
    Custom::AiAssistantInbox.where(account_id: account.id).delete_all
    message = incoming_message

    expect { described_class.new(message: message).perform }
      .not_to change(Message, :count)
  end

  it 'does nothing after a human agent assigned the conversation' do
    enable_assistant(account, inbox)
    conversation.update!(assignee: create(:user, account: account))
    message = incoming_message

    expect { described_class.new(message: message).perform }
      .not_to(change { conversation.messages.outgoing.count })
  end

  it 'does nothing after a human agent replied' do
    enable_assistant(account, inbox)
    human = create(:user, account: account)
    create(:message, account: account, inbox: inbox, conversation: conversation, sender: human,
                     message_type: 'outgoing', private: false, content: 'A human is here.')
    message = incoming_message

    expect { described_class.new(message: message).perform }
      .not_to(change { conversation.messages.outgoing.count })
  end

  it 'does nothing when the conversation reply limit is reached' do
    enable_assistant(account, inbox, max_replies_per_conversation: 1)
    Custom::AiAssistantReplyLog.create!(account: account, conversation: conversation)
    message = incoming_message

    expect { described_class.new(message: message).perform }
      .not_to change(Message, :count)
  end

  it 'does nothing when the daily reply limit is reached' do
    enable_assistant(account, inbox, daily_reply_limit: 1)
    Custom::AiAssistantReplyLog.create!(account: account, conversation: conversation)
    message = incoming_message

    expect { described_class.new(message: message).perform }
      .not_to change(Message, :count)
  end

  it 'does nothing when a newer message is waiting for a reply' do
    enable_assistant(account, inbox)
    old_message = incoming_message
    create(:message, account: account, inbox: inbox, conversation: conversation, sender: conversation.contact,
                     message_type: 'incoming', content: 'Any update?')

    expect { described_class.new(message: old_message).perform }
      .not_to(change { conversation.messages.outgoing.count })
  end

  it 'hands off the conversation when the model asks for a human' do
    team = create(:team, account: account)
    enable_assistant(account, inbox, handoff_label: 'needs-human', handoff_team_id: team.id)
    allow(completion).to receive(:complete).and_return({ 'action' => 'handoff', 'reason' => 'Needs a human' })
    message = incoming_message

    expect { described_class.new(message: message).perform }
      .to(change { conversation.messages.outgoing.where(private: true).count }.by(1))

    expect(Custom::AiAssistantConversationState.where(conversation_id: conversation.id).count).to eq(1)
    expect(conversation.reload.team_id).to eq(team.id)
    expect(conversation.reload.label_list).to include('needs-human')
    expect(conversation.messages.outgoing.where(private: true).last.content).to include('Needs a human')
  end

  it 'does not hand off twice for the same conversation' do
    enable_assistant(account, inbox, handoff_label: 'needs-human')
    allow(completion).to receive(:complete).and_return({ 'action' => 'handoff', 'reason' => 'Needs a human' })
    message = incoming_message

    described_class.new(message: message).perform
    expect { described_class.new(message: message).perform }
      .not_to(change { conversation.messages.where(private: true).count })
  end

  it 'logs the failure and sends no reply when the LLM request fails' do
    enable_assistant(account, inbox)
    allow(completion).to receive(:complete).and_raise(Custom::AiAssistant::ChatCompletionService::RequestError, 'boom')
    message = incoming_message

    expect { described_class.new(message: message).perform }
      .not_to(change { conversation.messages.outgoing.count })
  end
end
