# frozen_string_literal: true

class Api::V1::Accounts::CustomAi::KnowledgeEntriesController < Api::V1::Accounts::BaseController
  before_action :check_admin_authorization?
  before_action :fetch_entry, only: [:update, :destroy]

  def index
    entries = Current.account.custom_ai_assistant_knowledge_entries.order(updated_at: :desc, id: :desc)
    render json: { payload: entries.map { |entry| serialize(entry) } }
  end

  def create
    entry = Current.account.custom_ai_assistant_knowledge_entries.new(entry_params)
    entry.save!
    render json: serialize(entry), status: :created
  rescue ActiveRecord::RecordInvalid => e
    render_invalid(e)
  end

  def update
    @entry.update!(entry_params)
    render json: serialize(@entry)
  rescue ActiveRecord::RecordInvalid => e
    render_invalid(e)
  end

  def destroy
    @entry.destroy!
    head :ok
  end

  private

  def fetch_entry
    @entry = Current.account.custom_ai_assistant_knowledge_entries.find(params[:id])
  end

  def entry_params
    params.permit(:title, :content)
  end

  def serialize(entry)
    {
      id: entry.id,
      title: entry.title,
      content: entry.content,
      created_at: entry.created_at,
      updated_at: entry.updated_at
    }
  end

  def render_invalid(error)
    render json: { error: error.record.errors.full_messages.join(', ') }, status: :unprocessable_entity
  end
end
