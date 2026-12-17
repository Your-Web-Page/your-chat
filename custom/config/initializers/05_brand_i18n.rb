# frozen_string_literal: true

# Replaces the upstream brand name in translated text with the configured
# installation brand while leaving URLs and machine identifiers unchanged.
# Skipped in tests to keep upstream translation specs unchanged.
Rails.application.config.to_prepare do
  next if Rails.env.test?

  extension = Custom::BrandI18nExtension
  I18n.singleton_class.prepend(extension) unless I18n.singleton_class.ancestors.include?(extension)
end
