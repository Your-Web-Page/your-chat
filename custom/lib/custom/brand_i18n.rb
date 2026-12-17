# frozen_string_literal: true

module Custom::BrandI18n
  # Matches the product name but leaves URLs, emails, and identifier-like names
  # such as "app.chatwoot.com" or "X-Chatwoot-Client-Version" unchanged.
  BRAND_PATTERN = %r{(?<![A-Za-z0-9._@/-])((?:your\s+)?)chatwoot(?![A-Za-z0-9_@/-]|\.[A-Za-z])}i

  class << self
    def localize(value)
      case value
      when String
        localize_string(value)
      when Array
        value.map { |item| localize(item) }
      when Hash
        value.transform_values { |item| localize(item) }
      else
        value
      end
    end

    private

    def localize_string(text)
      name = brand_name
      core_name = name.sub(/\Ayour\s+/i, '')
      text.gsub(BRAND_PATTERN) do
        leading = Regexp.last_match(1).to_s
        leading.empty? ? name : "#{leading}#{core_name}"
      end
    end

    def brand_name
      Custom::Branding.values['INSTALLATION_NAME'].presence || 'Your Chat'
    end
  end
end
