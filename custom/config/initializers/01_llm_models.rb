# frozen_string_literal: true

# Adds the custom AI assistant feature to Llm::Models without editing the
# main config/llm.yml. The model list lives in custom/config/llm.yml.
Rails.application.config.to_prepare do
  extension = Custom::LlmModelsExtension
  Llm::Models.singleton_class.prepend(extension) unless Llm::Models.singleton_class.ancestors.include?(extension)
end
