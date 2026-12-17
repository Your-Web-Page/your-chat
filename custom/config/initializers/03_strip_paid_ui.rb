# frozen_string_literal: true

# Removes paid and enterprise features from Super Admin -> Settings.
# The custom settings view in custom/app/views also removes all billing,
# plan, and upgrade sections.
Rails.application.config.to_prepare do
  extension = Custom::SuperAdminFeaturesExtension
  helper = SuperAdmin::FeaturesHelper.singleton_class
  helper.prepend(extension) unless helper.ancestors.include?(extension)
end
