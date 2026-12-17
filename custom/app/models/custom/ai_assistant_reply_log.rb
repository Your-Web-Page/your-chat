# frozen_string_literal: true

class Custom::AiAssistantReplyLog < ApplicationRecord
  self.table_name = 'custom_ai_assistant_reply_logs'

  belongs_to :account
  belongs_to :conversation
end
