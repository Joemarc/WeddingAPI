# frozen_string_literal: true

class Faq < ApplicationRecord
  # Associations
  belongs_to :site

  # Validations
  validates :question, :answer, presence: true

  # Scopes
  scope :ordered, -> { order(position: :asc, created_at: :asc) }
end
