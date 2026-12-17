# frozen_string_literal: true

module Custom::OnboardingControllerExtension
  private

  def ensure_installation_onboarding
    redirect_to '/' unless Custom::InstallationOnboarding.required?
  end
end
