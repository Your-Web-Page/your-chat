# frozen_string_literal: true

# TLS often ends at Cloudflare or another reverse proxy. Rails must know the
# browser used HTTPS, or the Origin check on Super Admin forms fails with 422
# because request.base_url is http://. Do not enable force_ssl here: behind
# Cloudflare Flexible SSL it causes a redirect loop.
Rails.application.configure do
  next unless Rails.env.production?

  assume_ssl = ENV.fetch('ASSUME_SSL', nil).presence
  config.assume_ssl = assume_ssl.nil? ? true : ActiveModel::Type::Boolean.new.cast(assume_ssl)
end
