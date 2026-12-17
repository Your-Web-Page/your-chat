# frozen_string_literal: true

class Custom::AiAssistant::ReplyService
  AGENT_BOT_NAME = 'AI Assistant'.freeze
  AGENT_BOT_DESCRIPTION = 'Sends replies written by the custom AI assistant'.freeze
  MAX_REPLY_CHARS = 150_000
  MAX_HANDOFF_NOTE_CHARS = 1000
  MAX_HANDOFF_REASON_CHARS = 500

  def initialize(message)
    @message = message
    @conversation = message.conversation
    @account = message.account
  end

  def perform
    return unless triggerable?
    return unless setting&.enabled?
    return unless inbox_enabled?
    return unless auto_reply_eligible?

    answer = answer_for_customer
    return if answer.blank?

    if answer['action'] == 'handoff'
      handoff!(answer['reason'])
    else
      create_reply!(answer['message'])
    end
  rescue Custom::AiAssistant::ChatCompletionService::ConfigurationError => e
    Rails.logger.warn("[Custom::AiAssistant] #{e.message}")
  rescue Custom::AiAssistant::ChatCompletionService::RequestError => e
    Rails.logger.error("[Custom::AiAssistant] LLM request failed for message #{@message.id}: #{e.message}")
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error(
      "[Custom::AiAssistant] Could not save output for message #{@message.id}: #{e.record.errors.full_messages.join(', ')}"
    )
  end

  private

  def triggerable?
    @message.incoming? && !@message.private? && @message.content.present? && @conversation.inbox.web_widget?
  end

  def setting
    @setting ||= Custom::AiAssistantSetting.find_by(account_id: @account.id)
  end

  def inbox_enabled?
    Custom::AiAssistantInbox.exists?(account_id: @account.id, inbox_id: @conversation.inbox_id)
  end

  def auto_reply_eligible?
    (@conversation.open? || @conversation.pending?) &&
      @conversation.assignee_id.blank? &&
      !human_replied? &&
      !handed_off? &&
      latest_message? &&
      !conversation_limit_reached? &&
      !daily_limit_reached?
  end

  def answer_for_customer
    messages = Custom::AiAssistant::PromptBuilder.new(
      account: @account, setting: setting, conversation: @conversation
    ).build
    Custom::AiAssistant::ChatCompletionService.new(
      account: @account,
      messages: messages,
      provider: setting.provider,
      model: setting.model
    ).complete
  end

  def create_reply!(text)
    return if text.blank?

    @conversation.with_lock do
      refresh_setting
      next unless reply_allowed_after_lock?

      bot = ensure_agent_bot!
      @conversation.messages.create!(
        account: @account,
        inbox: @conversation.inbox,
        sender: bot,
        message_type: :outgoing,
        content: text.truncate(MAX_REPLY_CHARS),
        private: false
      )
      Custom::AiAssistantReplyLog.create!(account: @account, conversation: @conversation)
    end
  end

  def reply_allowed_after_lock?
    setting.present? && setting.enabled? &&
      inbox_enabled? &&
      (@conversation.open? || @conversation.pending?) &&
      @conversation.assignee_id.blank? &&
      !human_replied? &&
      !handed_off? &&
      latest_message? &&
      !conversation_limit_reached? &&
      !daily_limit_reached?
  end

  def handoff!(reason)
    @conversation.with_lock do
      refresh_setting
      next unless handoff_allowed_after_lock?

      mark_handed_off!(reason)
      apply_handoff_settings(reason)
    end
  end

  def handoff_allowed_after_lock?
    setting.present? && setting.enabled? &&
      inbox_enabled? &&
      @conversation.assignee_id.blank? &&
      !human_replied? &&
      !handed_off?
  end

  def mark_handed_off!(reason)
    Custom::AiAssistantConversationState.create!(
      account: @account,
      conversation: @conversation,
      handed_off_at: Time.current,
      handoff_reason: reason.to_s.truncate(MAX_HANDOFF_REASON_CHARS)
    )
  end

  def apply_handoff_settings(reason)
    @conversation.add_labels([setting.handoff_label]) if setting.handoff_label.present?
    @conversation.update!(team_id: setting.handoff_team_id) if setting.handoff_team_id.present?
    create_handoff_note(reason)
  end

  def create_handoff_note(reason)
    content = 'AI assistant handed this conversation off to a human agent.'
    content = "#{content} Reason: #{reason}" if reason.present?
    @conversation.messages.create!(
      account: @account,
      inbox: @conversation.inbox,
      sender: ensure_agent_bot!,
      message_type: :outgoing,
      content: content.truncate(MAX_HANDOFF_NOTE_CHARS),
      private: true
    )
  end

  def ensure_agent_bot!
    bot = setting.agent_bot || @account.agent_bots.find_by(name: AGENT_BOT_NAME)
    bot ||= @account.agent_bots.create!(name: AGENT_BOT_NAME, description: AGENT_BOT_DESCRIPTION)
    setting.update!(agent_bot: bot) if setting.agent_bot_id != bot.id
    bot
  end

  def refresh_setting
    @setting = Custom::AiAssistantSetting.find_by(account_id: @account.id)
  end

  def human_replied?
    @conversation.messages.outgoing.where(private: false, sender_type: 'User').exists?
  end

  def handed_off?
    Custom::AiAssistantConversationState.exists?(conversation_id: @conversation.id)
  end

  def latest_message?
    latest = @conversation.messages.chat.reorder(created_at: :desc, id: :desc).first
    latest&.id == @message.id
  end

  def conversation_limit_reached?
    Custom::AiAssistantReplyLog.where(conversation_id: @conversation.id).count >= setting.max_replies_per_conversation
  end

  def daily_limit_reached?
    Custom::AiAssistantReplyLog.where(account_id: @account.id)
                               .where(created_at: Time.current.beginning_of_day..)
                               .count >= setting.daily_reply_limit
  end
end
