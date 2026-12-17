# frozen_string_literal: true

class Api::V1::Accounts::CustomAi::SettingsController < Api::V1::Accounts::BaseController
  before_action :check_admin_authorization?

  def show
    render json: serialize(setting)
  end

  def update
    permitted = settings_params
    inbox_ids = requested_inbox_ids(permitted)
    return if performed?

    setting.assign_attributes(permitted.except('inbox_ids'))
    save_setting(setting, inbox_ids)
    render json: serialize(setting)
  rescue ActiveRecord::RecordInvalid => e
    render json: { error: e.record.errors.full_messages.join(', ') }, status: :unprocessable_entity
  end

  private

  def setting
    @setting ||= Custom::AiAssistantSetting.find_or_initialize_by(account_id: Current.account.id)
  end

  def settings_params
    params.permit(:enabled, :provider, :model, :instructions, :max_replies_per_conversation, :daily_reply_limit,
                  :handoff_label, :handoff_team_id, inbox_ids: [])
  end

  def requested_inbox_ids(permitted)
    return nil unless permitted.key?('inbox_ids')

    ids = Array(permitted[:inbox_ids]).map(&:to_i).uniq
    valid_ids = Current.account.inboxes.where(id: ids).pluck(:id)
    unless valid_ids.sort == ids.sort
      render json: { error: 'One or more inboxes are invalid for this account' }, status: :unprocessable_entity
      return []
    end
    ids
  end

  def save_setting(record, inbox_ids)
    ActiveRecord::Base.transaction do
      record.account = Current.account
      record.save!
      replace_inboxes(inbox_ids) unless inbox_ids.nil?
    end
  end

  def replace_inboxes(inbox_ids)
    scope = Custom::AiAssistantInbox.where(account_id: Current.account.id)
    scope.where.not(inbox_id: inbox_ids).delete_all
    existing_ids = scope.pluck(:inbox_id)
    (inbox_ids - existing_ids).each do |inbox_id|
      Custom::AiAssistantInbox.create!(account_id: Current.account.id, inbox_id: inbox_id)
    end
  end

  def serialize(record)
    provider = record.provider.presence || Custom::Config.default_provider
    {
      enabled: record.enabled?,
      provider: provider,
      model: record.model.to_s,
      providers: Custom::Config.provider_options,
      instructions: record.instructions.to_s,
      max_replies_per_conversation: record.max_replies_per_conversation,
      daily_reply_limit: record.daily_reply_limit,
      handoff_label: record.handoff_label.to_s,
      handoff_team_id: record.handoff_team_id,
      inbox_ids: Custom::AiAssistantInbox.where(account_id: Current.account.id).order(:inbox_id).pluck(:inbox_id),
      ai_configured: Custom::Config.configured?(provider)
    }
  end
end
