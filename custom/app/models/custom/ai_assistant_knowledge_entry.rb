# frozen_string_literal: true

class Custom::AiAssistantKnowledgeEntry < ApplicationRecord
  self.table_name = 'custom_ai_assistant_knowledge_entries'

  belongs_to :account

  validates :title, presence: true, length: { maximum: 200 }
  validates :content, presence: true, length: { maximum: 20_000 }
end
