# frozen_string_literal: true

module Custom::LlmModelsExtension
  CUSTOM_FEATURES = YAML.load_file(Rails.root.join('custom/config/llm.yml')).fetch('features').freeze

  def features
    super.merge(CUSTOM_FEATURES)
  end
end
