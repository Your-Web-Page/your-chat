# frozen_string_literal: true

module Custom::InstallationOnboarding
  def self.required?
    Redis::Alfred.get(Redis::Alfred::CHATWOOT_INSTALLATION_ONBOARDING).present? || User.none?
  end
end
