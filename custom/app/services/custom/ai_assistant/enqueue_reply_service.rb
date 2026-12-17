# frozen_string_literal: true

class Custom::AiAssistant::EnqueueReplyService
  def initialize(message)
    @message = message
  end

  def perform
    return unless eligible?

    Custom::AiAssistantReplyJob.perform_later(@message.id)
  rescue StandardError => e
    Rails.logger.error("[Custom::AiAssistant] Could not enqueue reply job for message #{@message.id}: #{e.message}")
  end

  private

  def eligible?
    return false unless @message.incoming? && !@message.private? && @message.content.present?
    return false unless @message.inbox.web_widget?

    setting = Custom::AiAssistantSetting.find_by(account_id: @message.account_id, enabled: true)
    return false unless setting && Custom::Config.configured?(setting.provider)

    Custom::AiAssistantInbox.exists?(account_id: @message.account_id, inbox_id: @message.inbox_id)
  end
end
