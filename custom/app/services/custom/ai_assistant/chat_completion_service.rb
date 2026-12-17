# frozen_string_literal: true

require 'faraday'

class Custom::AiAssistant::ChatCompletionService
  class ConfigurationError < StandardError; end
  class RequestError < StandardError; end

  REQUEST_TIMEOUT_SECONDS = 30
  OPEN_TIMEOUT_SECONDS = 10
  MAX_ERROR_BODY_CHARS = 300

  def initialize(account:, messages:, provider: nil, model: nil)
    @account = account
    @messages = messages
    @provider = provider.to_s.presence || Custom::Config.default_provider
    @model = model.to_s.presence
  end

  def complete
    response = post_chat_completion
    content = response.dig('choices', 0, 'message', 'content')
    parse_content(content)
  end

  private

  def post_chat_completion
    response = perform_request
    raise_for_status(response)
    parse_response(response.body)
  rescue Faraday::Error => e
    raise RequestError, "LLM request failed: #{e.message}"
  rescue JSON::ParserError => e
    raise RequestError, "Invalid LLM response: #{e.message}"
  rescue Custom::Config::UnknownProviderError => e
    raise ConfigurationError, e.message
  end

  def perform_request
    connection(api_key).post(chat_completions_url, request_payload.to_json)
  end

  def api_key
    key = Custom::Config.api_key(@provider)
    return key if key.present?

    raise ConfigurationError,
          "AI assistant API key is not configured for #{provider_definition.fetch('display_name')}. " \
          "Set #{provider_definition.fetch('api_key_env')}."
  end

  def raise_for_status(response)
    return if response.success?

    raise RequestError,
          "LLM request failed with status #{response.status}: #{response.body.to_s.truncate(MAX_ERROR_BODY_CHARS)}"
  end

  def parse_response(body)
    parsed = JSON.parse(body)
    raise RequestError, 'LLM returned an unexpected response format' unless parsed.is_a?(Hash)

    parsed
  end

  def provider_definition
    @provider_definition ||= Custom::Config.provider_definition(@provider)
  end

  def chat_completions_url
    "#{Custom::Config.base_url(@provider).chomp('/')}/chat/completions"
  end

  def connection(api_key)
    Faraday.new(headers: { 'Authorization' => "Bearer #{api_key}", 'Content-Type' => 'application/json' }) do |faraday|
      faraday.options.timeout = REQUEST_TIMEOUT_SECONDS
      faraday.options.open_timeout = OPEN_TIMEOUT_SECONDS
    end
  end

  def request_payload
    { model: resolved_model, messages: @messages }
  end

  def resolved_model
    return @model if @model.present?
    return default_openai_model if @provider == Custom::Config.default_provider

    Custom::Config.default_model_for(@provider)
  end

  def default_openai_model
    Llm::FeatureRouter.resolve(feature: 'ai_assistant', account: @account)[:model]
  rescue Llm::FeatureRouter::UnknownFeatureError => e
    raise ConfigurationError, e.message
  end

  def parse_content(content)
    text = content.to_s.strip
    raise RequestError, 'LLM returned an empty response' if text.blank?

    parsed = extract_json(text)
    return normalize_answer(parsed) if parsed.is_a?(Hash)

    { 'action' => 'reply', 'message' => text }
  end

  def extract_json(text)
    fenced = text.match(/```(?:json)?\s*(\{.*?\})\s*```/m)
    candidate = fenced ? fenced[1] : text[/\{.*\}/m]
    JSON.parse(candidate) if candidate
  rescue JSON::ParserError
    nil
  end

  def normalize_answer(parsed)
    message = parsed['message'].to_s.strip
    return { 'action' => 'reply', 'message' => message } if parsed['action'].to_s != 'handoff' && message.present?

    { 'action' => 'handoff', 'reason' => handoff_reason(parsed['reason']) }
  end

  def handoff_reason(reason)
    reason.to_s.presence || 'The assistant could not answer this question.'
  end
end
