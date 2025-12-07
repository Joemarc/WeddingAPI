# frozen_string_literal: true

class Template < ApplicationRecord
  # Associations
  has_many :sites, dependent: :restrict_with_error

  # Validations
  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true
  validates :category, inclusion: {
    in: %w[elegant boheme moderne champetre minimaliste],
    allow_nil: true
  }

  # Scopes
  scope :premium, -> { where(is_premium: true) }
  scope :free, -> { where(is_premium: false) }
  scope :by_category, ->(category) { where(category: category) if category.present? }
end
