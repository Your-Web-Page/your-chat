# frozen_string_literal: true

# Fresh deployments show the onboarding form even when the Redis key set by
# db:seed is missing, for example after Redis data is cleared. Skipped in tests
# to keep the upstream installation onboarding specs unchanged.
Rails.application.config.to_prepare do
  next if Rails.env.test?

  dashboard_extension = Custom::DashboardOnboardingExtension
  DashboardController.prepend(dashboard_extension) unless DashboardController.ancestors.include?(dashboard_extension)

  onboarding_extension = Custom::OnboardingControllerExtension
  onboarding_controller = Installation::OnboardingController
  onboarding_controller.prepend(onboarding_extension) unless onboarding_controller.ancestors.include?(onboarding_extension)
end
