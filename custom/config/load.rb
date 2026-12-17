# frozen_string_literal: true

# Loader for the fork's custom extension folder.
# config/application.rb requires this file. All fork code lives under custom/,
# so upstream Chatwoot updates stay easy to merge.
Rails.application.configure do
  custom_root = Rails.root.join('custom')

  custom_lib = custom_root.join('lib').to_s
  config.autoload_paths << custom_lib
  config.eager_load_paths << custom_lib

  Dir[custom_root.join('app', '*').to_s].sort.each do |path|
    next unless File.directory?(path)

    config.autoload_paths << path
    config.eager_load_paths << path
  end

  config.paths['db/migrate'] << custom_root.join('db', 'migrate').to_s

  views_path = custom_root.join('app', 'views')
  config.paths['app/views'].unshift(views_path.to_s) if views_path.exist?
end

Chatwoot::Application.initializer 'custom.load_initializers' do
  Dir[Rails.root.join('custom/config/initializers/*.rb')].sort.each { |file| require file }
end
