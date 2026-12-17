# frozen_string_literal: true

class Custom::AiAssistantConversationState < ApplicationRecord
  self.table_name = 'custom_ai_assistant_conversation_states'

  belongs_to :account
  belongs_to :conversation

  validates :conversation_id, uniqueness: true
end
