# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Custom branding API', type: :request do
  let(:account) { create(:account) }
  let(:admin) { create(:user, account: account, role: :administrator) }
  let(:agent) { create(:user, account: account, role: :agent) }
  let(:branding_url) { "/api/v1/accounts/#{account.id}/custom_ai/branding" }

  it 'returns unauthorized without authentication' do
    get branding_url, as: :json

    expect(response).to have_http_status(:unauthorized)
  end

  it 'forbids agents from reading and changing branding settings' do
    get branding_url, headers: agent.create_new_auth_token, as: :json
    expect(response).to have_http_status(:unauthorized)

    patch branding_url, params: { hide_branding: true }, headers: agent.create_new_auth_token, as: :json
    expect(response).to have_http_status(:unauthorized)
  end

  it 'returns branding off by default for an administrator' do
    get branding_url, headers: admin.create_new_auth_token, as: :json

    expect(response).to have_http_status(:success)
    expect(response.parsed_body['hide_branding']).to be(false)
  end

  it 'turns branding off and on' do
    patch branding_url, params: { hide_branding: true }, headers: admin.create_new_auth_token, as: :json
    expect(response).to have_http_status(:success)
    expect(response.parsed_body['hide_branding']).to be(true)
    expect(account.reload.feature_enabled?('disable_branding')).to be(true)

    patch branding_url, params: { hide_branding: false }, headers: admin.create_new_auth_token, as: :json
    expect(response).to have_http_status(:success)
    expect(response.parsed_body['hide_branding']).to be(false)
    expect(account.reload.feature_enabled?('disable_branding')).to be(false)
  end

  it 'rejects a request without the hide_branding key' do
    patch branding_url, params: {}, headers: admin.create_new_auth_token, as: :json

    expect(response).to have_http_status(:unprocessable_entity)
  end
end
