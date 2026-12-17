# frozen_string_literal: true

module Custom::BrandI18nExtension
  def t(...)
    Custom::BrandI18n.localize(super)
  end

  def translate(...)
    Custom::BrandI18n.localize(super)
  end
end
