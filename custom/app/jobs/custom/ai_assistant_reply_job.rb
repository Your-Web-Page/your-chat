# frozen_string_literal: true

class Custom::AiAssistantReplyJob < ApplicationJob
  queue_as :default

  def perform(message_id)
    message = Message.find_by(id: message_id)
    return if message.blank?

    Custom::AiAssistant::ReplyService.new(message: message).perform
  end
end
