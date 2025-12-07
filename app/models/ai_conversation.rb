# frozen_string_literal: true

class AiConversation < ApplicationRecord
  belongs_to :site
  belongs_to :user

  enum :role, { user: "user", assistant: "assistant" }

  validates :role, presence: true
  validates :content, presence: true

  scope :recent, -> { order(created_at: :desc).limit(50) }
  scope :for_context, -> { order(created_at: :asc).limit(10) }
  scope :for_field, ->(field) { where(target_field: field) }

  def to_message_format
    { role: role, content: content }
  end
end
