# frozen_string_literal: true

module Custom::Message
  private

  def execute_after_create_commit_callbacks
    super
    Custom::AiAssistant::EnqueueReplyService.new(self).perform
  end
end
