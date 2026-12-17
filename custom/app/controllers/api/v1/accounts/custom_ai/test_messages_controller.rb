# frozen_string_literal: true

class Api::V1::Accounts::CustomAi::TestMessagesController < Api::V1::Accounts::BaseController
  before_action :check_admin_authorization?

  MAX_QUESTION_LENGTH = 2000

  def create
    question = params[:question].to_s.strip
    return render_error('Question is required') if question.blank?
    return render_error("Question is longer than #{MAX_QUESTION_LENGTH} characters") if question.length > MAX_QUESTION_LENGTH

    setting = build_setting
    prompt = Custom::AiAssistant::PromptBuilder.new(
      account: Current.account, setting: setting, question: question
    ).build_for_test
    answer = Custom::AiAssistant::ChatCompletionService.new(
      account: Current.account,
      messages: prompt,
      provider: setting.provider,
      model: setting.model
    ).complete
    render json: { action: answer['action'], reply: answer['message'].to_s, reason: answer['reason'].to_s }
  rescue Custom::AiAssistant::ChatCompletionService::ConfigurationError,
         Custom::AiAssistant::ChatCompletionService::RequestError => e
    render_error(e.message)
  end

  private

  def build_setting
    Custom::AiAssistantSetting.find_by(account_id: Current.account.id) ||
      Custom::AiAssistantSetting.new(account: Current.account)
  end

  def render_error(message)
    render json: { error: message }, status: :unprocessable_entity
  end
end
