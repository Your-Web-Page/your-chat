# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Super Admin account features', type: :request do
  let!(:super_admin) { create(:super_admin) }
  let!(:account) { create(:account) }

  before { sign_in(super_admin, scope: :super_admin) }

  it 'shows free account feature toggles on the account edit page' do
    get "/super_admin/accounts/#{account.id}/edit"

    expect(response).to have_http_status(:success)
    expect(response.body).to include('enabled_features[feature_help_center]')
    expect(response.body).not_to include('enabled_features[feature_disable_branding]')
  end

  it 'shows the features tab on the account page' do
    get "/super_admin/accounts/#{account.id}"

    expect(response).to have_http_status(:success)
    expect(response.body).to include('panel-features')
    expect(response.body).to include('Help Center')
  end

  it 'updates a free account feature from the account form' do
    patch "/super_admin/accounts/#{account.id}", params: {
      account: { name: account.name, locale: account.locale, status: account.status },
      enabled_features: { feature_ip_lookup: true }
    }

    expect(response).to have_http_status(:redirect)
    expect(account.reload.feature_enabled?('ip_lookup')).to be true
  end
end
