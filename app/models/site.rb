# frozen_string_literal: true

class Site < ApplicationRecord
  # Associations
  belongs_to :user
  belongs_to :template

  has_many :locations, dependent: :destroy
  has_many :events, dependent: :destroy
  has_many :guest_groups, dependent: :destroy
  has_many :guests, dependent: :destroy
  has_many :gallery_images, dependent: :destroy
  has_many :accommodations, dependent: :destroy
  has_many :faqs, dependent: :destroy
  has_one :cash_fund, dependent: :destroy
  has_many :ai_conversations, dependent: :destroy

  # Secure password for site protection (optional)
  has_secure_password validations: false

  # Validations
  validates :slug, presence: true, uniqueness: true
  validates :partner1_name, :partner2_name, :wedding_date, presence: true
  validates :custom_domain, uniqueness: true, allow_nil: true

  # Scopes
  scope :published, -> { where(is_published: true) }
  scope :paid, -> { where(is_paid: true) }
  scope :upcoming, -> { where("wedding_date >= ?", Date.current) }

  # Callbacks
  before_validation :generate_slug, on: :create

  # Instance methods
  def password_protected?
    password_digest.present?
  end

  def couple_names
    "#{partner1_name} & #{partner2_name}"
  end

  def confirmed_guests_count
    guests.confirmed.count
  end

  def pending_guests_count
    guests.pending.count
  end

  private

  def generate_slug
    return if slug.present?

    base = "#{partner1_name}-#{partner2_name}-#{wedding_date&.year}".parameterize
    self.slug = base

    counter = 1
    while Site.exists?(slug: self.slug)
      self.slug = "#{base}-#{counter}"
      counter += 1
    end
  end
end
