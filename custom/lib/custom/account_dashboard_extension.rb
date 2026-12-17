# frozen_string_literal: true

module Custom::AccountDashboardExtension
  def attribute_types
    super.merge(all_features: Custom::AccountFeaturesField)
  end

  def show_page_attributes
    (super + [:all_features]).uniq
  end

  def form_attributes(action = nil)
    (super + [:all_features]).uniq
  end
end
