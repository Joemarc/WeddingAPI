# frozen_string_literal: true

class Accommodation < ApplicationRecord
  # Associations
  belongs_to :site

  # Validations
  validates :name, presence: true
  validates :website, format: { with: URI::DEFAULT_PARSER.make_regexp(%w[http https]) }, allow_blank: true

  # Scopes
  scope :ordered, -> { order(position: :asc, created_at: :asc) }
end
