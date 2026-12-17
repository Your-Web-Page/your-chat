# frozen_string_literal: true

class AddProviderAndModelToCustomAiAssistantSettings < ActiveRecord::Migration[8.0]
  def change
    add_column :custom_ai_assistant_settings, :provider, :string, null: false, default: 'openai'
    add_column :custom_ai_assistant_settings, :model, :string
  end
end
