# frozen_string_literal: true

class Custom::AiAssistantInbox < ApplicationRecord
  self.table_name = 'custom_ai_assistant_inboxes'

  belongs_to :account
  belongs_to :inbox

  validates :inbox_id, uniqueness: { scope: :account_id }
  validate :inbox_belongs_to_account

  private

  def inbox_belongs_to_account
    return if inbox.present? && inbox.account_id == account_id

    errors.add(:inbox_id, 'is not an inbox in this account')
  end
end
