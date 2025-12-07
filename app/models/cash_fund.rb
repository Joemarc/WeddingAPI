# frozen_string_literal: true

class CashFund < ApplicationRecord
  # Associations
  belongs_to :site
  has_many :contributions, dependent: :destroy

  # Validations
  validates :title, presence: true
  validates :goal_cents, numericality: { greater_than: 0 }, allow_nil: true

  # Instance methods
  def goal_amount
    return nil unless goal_cents
    goal_cents / 100.0
  end

  def total_raised_cents
    contributions.completed.sum(:amount_cents)
  end

  def total_raised
    total_raised_cents / 100.0
  end

  def progress_percentage
    return 0 unless goal_cents && goal_cents > 0
    [ (total_raised_cents.to_f / goal_cents * 100).round, 100 ].min
  end

  def contributors_count
    contributions.completed.count
  end
end
