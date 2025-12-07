# frozen_string_literal: true

class GuestGroup < ApplicationRecord
  # Associations
  belongs_to :site
  has_many :guests, dependent: :nullify

  # Validations
  validates :name, presence: true, uniqueness: { scope: :site_id }

  # Instance methods
  def guests_count
    guests.count
  end

  def confirmed_guests_count
    guests.confirmed.count
  end
end
