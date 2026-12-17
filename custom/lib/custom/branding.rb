# frozen_string_literal: true

module Custom::Branding
  CONFIG_PATH = 'custom/config/branding.yml'
  BOOLEAN_KEYS = %w[DISPLAY_MANIFEST].freeze

  class << self
    def values
      @values ||= defaults.merge(env_overrides).each_with_object({}) do |(key, value), result|
        result[key] = cast(key, value)
      end.freeze
    end

    def reset!
      @values = nil
    end

    private

    def defaults
      YAML.load_file(Rails.root.join(CONFIG_PATH)).fetch('branding')
    end

    def env_overrides
      defaults.keys.each_with_object({}) do |key, result|
        value = ENV.fetch(key, nil)
        next if value.nil? || value.empty?

        result[key] = value
      end
    end

    def cast(key, value)
      BOOLEAN_KEYS.include?(key) ? ActiveModel::Type::Boolean.new.cast(value) : value
    end
  end
end
