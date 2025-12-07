# frozen_string_literal: true

class Location < ApplicationRecord
  # Associations
  belongs_to :site
  has_many :events, dependent: :nullify

  # Enums
  enum :location_type, { ceremony: 0, reception: 1, both: 2, other: 3 }

  # Validations
  validates :name, :address, :city, presence: true
  validates :lat, numericality: { greater_than_or_equal_to: -90, less_than_or_equal_to: 90 }, allow_nil: true
  validates :lng, numericality: { greater_than_or_equal_to: -180, less_than_or_equal_to: 180 }, allow_nil: true

  # Instance methods
  def full_address
    [ address, postal_code, city, country ].compact.join(", ")
  end

  def has_coordinates?
    lat.present? && lng.present?
  end
end
