# frozen_string_literal: true

module Custom::Config
  class UnknownProviderError < StandardError; end

  DEFAULT_PROVIDER = 'openai'.freeze
  CONFIG_PATH = 'custom/config/llm.yml'.freeze

  class << self
    def default_provider
      DEFAULT_PROVIDER
    end

    def provider_ids
      providers.keys
    end

    def providers
      @providers ||= YAML.load_file(Rails.root.join(CONFIG_PATH)).fetch('custom_providers').freeze
    end

    def provider_definition(provider)
      key = provider.to_s.presence || DEFAULT_PROVIDER
      providers.fetch(key) { raise UnknownProviderError, "Unknown AI provider: #{key}" }
    end

    def models_for(provider)
      provider_definition(provider).fetch('models')
    end

    def default_model_for(provider)
      provider_definition(provider).fetch('default_model')
    end

    def api_key(provider)
      definition = provider_definition(provider)
      read_setting(definition['api_key_env'], definition['api_key_config']) ||
        read_setting(definition['fallback_api_key_env'], definition['fallback_api_key_config'])
    end

    def base_url(provider)
      definition = provider_definition(provider)
      read_setting(definition['base_url_env'], definition['base_url_config']).presence ||
        definition.fetch('base_url')
    end

    def configured?(provider)
      api_key(provider).present?
    end

    def provider_options
      provider_ids.map do |id|
        definition = provider_definition(id)
        {
          id: id,
          name: definition.fetch('display_name'),
          models: definition.fetch('models'),
          default_model: definition.fetch('default_model'),
          api_key_env: definition.fetch('api_key_env'),
          configured: configured?(id)
        }
      end
    end

    private

    def read_setting(env_name, config_name)
      value = ENV.fetch(env_name, nil).presence if env_name.present?
      return value if value.present?

      installation_value(config_name) if config_name.present?
    end

    def installation_value(name)
      InstallationConfig.find_by(name: name)&.value
    end
  end
end
