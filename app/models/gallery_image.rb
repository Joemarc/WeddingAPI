# frozen_string_literal: true

class GalleryImage < ApplicationRecord
  # Associations
  belongs_to :site

  # Validations
  validates :url, presence: true

  # Scopes
  scope :ordered, -> { order(position: :asc, created_at: :desc) }
end
