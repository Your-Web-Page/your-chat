# frozen_string_literal: true

# Chatwoot's db:chatwoot_prepare loads db/schema.rb and then runs db:seed
# before db:migrate on a fresh database. Rails 8 makes db:seed abort when any
# migration is pending, so the fork's migrations would block a fresh deploy.
# Run pending migrations before db:seed; db:chatwoot_prepare still runs
# db:migrate afterwards for existing databases.
namespace :custom do
  desc 'Apply pending migrations before db:seed (Rails 8 pending check)'
  task migrate: :environment do
    Rake::Task['db:migrate'].invoke
  end
end

Rake::Task['db:seed'].enhance(['custom:migrate'])
