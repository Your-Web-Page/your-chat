# frozen_string_literal: true

module Custom::DashboardOnboardingExtension
  private

  def ensure_installation_onboarding
    redirect_to '/installation/onboarding' if Custom::InstallationOnboarding.required?
  end
end
