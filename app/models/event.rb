# frozen_string_literal: true

class Event < ApplicationRecord
  # Associations
  belongs_to :site
  belongs_to :location, optional: true

  # Validations
  validates :name, :starts_at, presence: true
  validate :ends_at_after_starts_at

  # Scopes
  scope :ordered, -> { order(position: :asc, starts_at: :asc) }
  scope :upcoming, -> { where("starts_at >= ?", Time.current) }

  # Instance methods
  def duration
    return nil unless ends_at.present?
    ends_at - starts_at
  end

  def duration_in_hours
    return nil unless duration
    (duration / 1.hour).round(1)
  end

  private

  def ends_at_after_starts_at
    return unless ends_at.present? && starts_at.present?

    if ends_at <= starts_at
      errors.add(:ends_at, "must be after start time")
    end
  end
end
