# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Custom branding on public pages', type: :request do
  let(:account) { create(:account) }
  let(:web_widget) { create(:channel_widget, account: account) }

  describe 'widget page' do
    it 'keeps Chatwoot branding on by default' do
      get widget_url(website_token: web_widget.website_token)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include('disableBranding: false')
    end

    it 'hides Chatwoot branding when the custom setting is on' do
      Custom::BrandingSetting.create!(account: account, hide_branding: true)

      get widget_url(website_token: web_widget.website_token)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include('disableBranding: true')
    end
  end

  describe 'installation onboarding page' do
    it 'uses the Your Chat brand in the heading' do
      Redis::Alfred.set(Redis::Alfred::CHATWOOT_INSTALLATION_ONBOARDING, true)

      get '/installation/onboarding'

      expect(response).to have_http_status(:ok)
      expect(response.body).to include('Howdy, Welcome to Your Chat')
      expect(response.body).not_to include('Welcome to Chatwoot')
    ensure
      Redis::Alfred.delete(Redis::Alfred::CHATWOOT_INSTALLATION_ONBOARDING)
    end
  end

  describe 'help center footer' do
    let(:portal) { create(:portal, slug: 'custom-branding-portal', account: account, config: { layout: 'classic' }) }

    it 'shows the branding by default' do
      get "/hc/#{portal.slug}/en"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(I18n.t('public_portal.footer.made_with'))
    end

    it 'hides the branding when the custom setting is on' do
      Custom::BrandingSetting.create!(account: account, hide_branding: true)

      get "/hc/#{portal.slug}/en"

      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include(I18n.t('public_portal.footer.made_with'))
    end
  end
end
