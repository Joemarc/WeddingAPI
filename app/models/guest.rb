# frozen_string_literal: true

class Guest < ApplicationRecord
  # Associations
  belongs_to :site
  belongs_to :guest_group, optional: true

  # Enums
  enum :rsvp_status, { pending: 0, confirmed: 1, declined: 2, maybe: 3 }

  # Validations
  validates :first_name, :last_name, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true

  # Scopes
  scope :with_email, -> { where.not(email: [ nil, "" ]) }
  scope :alphabetical, -> { order(:last_name, :first_name) }
  scope :by_table, ->(table) { where(table_number: table) if table.present? }

  # Callbacks
  before_save :set_rsvp_at, if: :rsvp_status_changed?

  # Instance methods
  def full_name
    "#{first_name} #{last_name}"
  end

  def has_plus_one?
    plus_one_allowed && plus_one_name.present?
  end

  def total_guests
    has_plus_one? ? 2 : 1
  end

  private

  def set_rsvp_at
    self.rsvp_at = Time.current if rsvp_status != "pending"
  end
end
