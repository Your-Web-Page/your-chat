# frozen_string_literal: true

# TLS often ends at the reverse proxy (Dokploy/Traefik). Rails must know the
# browser used HTTPS, or the Origin check on Super Admin forms fails with 422
# because request.base_url is http://. See chatwoot/chatwoot#9880.
Rails.application.configure do
  force_ssl = ActiveModel::Type::Boolean.new.cast(ENV.fetch('FORCE_SSL', false))
  https_frontend = ENV.fetch('FRONTEND_URL', '').start_with?('https://')

  config.assume_ssl = true if force_ssl || https_frontend
end
