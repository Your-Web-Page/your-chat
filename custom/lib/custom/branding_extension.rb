# frozen_string_literal: true

module Custom::BrandingExtension
  def get(*args)
    config = super
    branding_values = Custom::Branding.values
    branding_values.each do |key, value|
      config[key] = value if config.key?(key)
    end
    config
  end

  def get_value(key)
    values = Custom::Branding.values
    string_key = key.to_s
    return values[string_key] if values.key?(string_key)

    super
  end
end
