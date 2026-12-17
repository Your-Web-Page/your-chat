# frozen_string_literal: true

module Custom::SuperAdminFeaturesExtension
  HIDDEN_FEATURE_KEYS = %w[captain].freeze

  def available_features
    super.reject do |key, attrs|
      HIDDEN_FEATURE_KEYS.include?(key.to_s) || attrs[:enterprise] || !attrs[:enabled]
    end
  end
end
