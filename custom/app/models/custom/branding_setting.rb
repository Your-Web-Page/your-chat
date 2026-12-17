# frozen_string_literal: true

class Custom::BrandingSetting < ApplicationRecord
  self.table_name = 'custom_branding_settings'

  belongs_to :account

  attribute :hide_branding, :boolean, default: false
end
