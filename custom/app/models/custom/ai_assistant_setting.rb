# frozen_string_literal: true

class Custom::AiAssistantSetting < ApplicationRecord
  self.table_name = 'custom_ai_assistant_settings'

  belongs_to :account
  belongs_to :agent_bot, class_name: 'AgentBot', optional: true
  belongs_to :handoff_team, class_name: 'Team', optional: true

  attribute :enabled, :boolean, default: false
  attribute :max_replies_per_conversation, :integer, default: 5
  attribute :daily_reply_limit, :integer, default: 200
  attribute :provider, :string, default: -> { Custom::Config.default_provider }

  validates :provider, inclusion: { in: ->(_) { Custom::Config.provider_ids } }
  validates :max_replies_per_conversation,
            numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 50 }
  validates :daily_reply_limit,
            numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 100_000 }
  validates :instructions, length: { maximum: 10_000 }, allow_nil: true
  validates :handoff_label, length: { maximum: 50 }, allow_nil: true
  validate :handoff_team_belongs_to_account
  validate :model_belongs_to_provider

  private

  def model_belongs_to_provider
    return if model.blank? || Custom::Config.provider_ids.exclude?(provider)
    return if Custom::Config.models_for(provider).include?(model)

    errors.add(:model, 'is not available for this provider')
  end

  def handoff_team_belongs_to_account
    return if handoff_team_id.blank?
    return if account.present? && account.teams.exists?(id: handoff_team_id)

    errors.add(:handoff_team_id, 'is not a team in this account')
  end
end
