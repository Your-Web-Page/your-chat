# frozen_string_literal: true

require 'rails_helper'
require 'rake'

RSpec.describe Rake::Task do
  it 'runs pending migrations before db:seed' do
    Rails.application.load_tasks

    expect(described_class.task_defined?('custom:migrate')).to be(true)
    expect(described_class['db:seed'].prerequisites).to include('custom:migrate')
  end
end
