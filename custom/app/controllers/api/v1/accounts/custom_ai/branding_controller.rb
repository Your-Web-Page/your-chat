# frozen_string_literal: true

class Api::V1::Accounts::CustomAi::BrandingController < Api::V1::Accounts::BaseController
  before_action :check_admin_authorization?

  def show
    render json: { hide_branding: setting.hide_branding == true }
  end

  def update
    unless params.key?('hide_branding')
      render json: { error: 'hide_branding is required' }, status: :unprocessable_entity
      return
    end

    setting.update!(hide_branding: ActiveModel::Type::Boolean.new.cast(params[:hide_branding]) == true)
    render json: { hide_branding: setting.hide_branding? }
  rescue ActiveRecord::RecordInvalid => e
    render json: { error: e.record.errors.full_messages.join(', ') }, status: :unprocessable_entity
  end

  private

  def setting
    @setting ||= Custom::BrandingSetting.find_or_initialize_by(account_id: Current.account.id)
  end
end
