# frozen_string_literal: true

# Overrides installation branding from custom/config/branding.yml and matching
# environment variables, so existing and fresh databases use the fork brand.
Rails.application.config.to_prepare do
  next if Rails.env.test?

  extension = Custom::BrandingExtension
  GlobalConfig.singleton_class.prepend(extension) unless GlobalConfig.singleton_class.ancestors.include?(extension)
end
