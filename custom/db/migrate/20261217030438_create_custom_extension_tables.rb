# frozen_string_literal: true

class CreateCustomExtensionTables < ActiveRecord::Migration[8.0]
  def change
    create_branding_settings
    create_ai_assistant_settings
    create_ai_assistant_inboxes
    create_ai_assistant_knowledge_entries
    create_ai_assistant_reply_logs
    create_ai_assistant_conversation_states
  end

  private

  def create_branding_settings
    create_table :custom_branding_settings do |t|
      t.bigint :account_id, null: false
      t.boolean :hide_branding, null: false, default: false

      t.timestamps
    end
    add_index :custom_branding_settings, :account_id, unique: true, name: 'idx_custom_branding_on_account'
  end

  def create_ai_assistant_settings
    create_table :custom_ai_assistant_settings do |t|
      t.bigint :account_id, null: false
      t.boolean :enabled, null: false, default: false
      t.text :instructions
      t.integer :max_replies_per_conversation, null: false, default: 5
      t.integer :daily_reply_limit, null: false, default: 200
      t.string :handoff_label
      t.bigint :handoff_team_id
      t.bigint :agent_bot_id

      t.timestamps
    end
    add_index :custom_ai_assistant_settings, :account_id, unique: true, name: 'idx_custom_ai_settings_on_account'
  end

  def create_ai_assistant_inboxes
    create_table :custom_ai_assistant_inboxes do |t|
      t.bigint :account_id, null: false
      t.bigint :inbox_id, null: false

      t.timestamps
    end
    add_index :custom_ai_assistant_inboxes, %i[account_id inbox_id], unique: true, name: 'idx_custom_ai_inboxes_on_account_inbox'
  end

  def create_ai_assistant_knowledge_entries
    create_table :custom_ai_assistant_knowledge_entries do |t|
      t.bigint :account_id, null: false
      t.string :title, null: false
      t.text :content, null: false

      t.timestamps
    end
    add_index :custom_ai_assistant_knowledge_entries, :account_id, name: 'idx_custom_ai_knowledge_on_account'
  end

  def create_ai_assistant_reply_logs
    create_table :custom_ai_assistant_reply_logs do |t|
      t.bigint :account_id, null: false
      t.bigint :conversation_id, null: false

      t.timestamps
    end
    add_index :custom_ai_assistant_reply_logs, %i[account_id created_at], name: 'idx_custom_ai_reply_logs_on_account_created'
    add_index :custom_ai_assistant_reply_logs, :conversation_id, name: 'idx_custom_ai_reply_logs_on_conversation'
  end

  def create_ai_assistant_conversation_states
    create_table :custom_ai_assistant_conversation_states do |t|
      t.bigint :account_id, null: false
      t.bigint :conversation_id, null: false
      t.datetime :handed_off_at
      t.string :handoff_reason

      t.timestamps
    end
    add_index :custom_ai_assistant_conversation_states, :conversation_id, unique: true, name: 'idx_custom_ai_states_on_conversation'
  end
end
