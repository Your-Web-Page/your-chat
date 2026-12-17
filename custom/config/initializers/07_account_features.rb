# frozen_string_literal: true

# The CE build removes enterprise/, which also removes the account feature
# field from AccountDashboard. Add the free feature toggles back.
Rails.application.config.to_prepare do
  extension = Custom::AccountDashboardExtension
  AccountDashboard.prepend(extension) unless AccountDashboard.ancestors.include?(extension)
end
