# frozen_string_literal: true

module Custom::Account
  def self.prepended(base)
    base.has_one :custom_branding_setting, class_name: 'Custom::BrandingSetting', dependent: :destroy
    base.has_one :custom_ai_assistant_setting, class_name: 'Custom::AiAssistantSetting', dependent: :destroy
    base.has_many :custom_ai_assistant_inboxes, class_name: 'Custom::AiAssistantInbox', dependent: :destroy
    base.has_many :custom_ai_assistant_knowledge_entries, class_name: 'Custom::AiAssistantKnowledgeEntry', dependent: :destroy
    base.has_many :custom_ai_assistant_reply_logs, class_name: 'Custom::AiAssistantReplyLog', dependent: :delete_all
  end

  # The free code already hides Chatwoot branding when this flag is on.
  # The custom branding setting lets the fork turn it on without a paid plan.
  def feature_enabled?(name)
    return true if name.to_s == 'disable_branding' && custom_branding_hidden?

    super
  end

  def custom_branding_hidden?
    custom_branding_setting&.hide_branding? || false
  end
end
