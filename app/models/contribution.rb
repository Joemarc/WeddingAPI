# frozen_string_literal: true

class Contribution < ApplicationRecord
  # Associations
  belongs_to :cash_fund

  # Enums
  enum :status, { pending: 0, completed: 1, failed: 2, refunded: 3 }

  # Validations
  validates :amount_cents, presence: true, numericality: { greater_than: 0 }
  validates :guest_name, presence: true
  validates :guest_email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :stripe_payment_id, uniqueness: true, allow_nil: true

  # Scopes
  scope :recent, -> { order(created_at: :desc) }

  # Instance methods
  def amount
    amount_cents / 100.0
  end

  def amount=(value)
    self.amount_cents = (value.to_f * 100).round
  end
end
