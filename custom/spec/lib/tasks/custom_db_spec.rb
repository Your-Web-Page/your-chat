# frozen_string_literal: true

require 'rails_helper'
require 'rake'

RSpec.describe 'custom database rake hooks' do
  it 'runs pending migrations before db:seed' do
    Rails.application.load_tasks

    expect(Rake::Task.task_defined?('custom:migrate')).to be(true)
    expect(Rake::Task['db:seed'].prerequisites).to include('custom:migrate')
  end
end
