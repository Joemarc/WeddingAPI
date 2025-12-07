# frozen_string_literal: true

class User < ApplicationRecord
  include Devise::JWT::RevocationStrategies::JTIMatcher

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :lockable, :jwt_authenticatable,
         jwt_revocation_strategy: self

  # Plans configuration
  # B2C: free (0€), premium (69€ one-shot)
  # B2B: pro (49€/month), pro_plus (99€/month)
  PLANS = {
    # B2C Plans
    free: {
      sites_limit: 1,
      guests_limit: 50,
      ai_generations_limit: 5,
      storage_limit_mb: 50,
      can_use_custom_domain: false,
      can_use_gallery: false,
      can_use_cash_fund: false,
      show_watermark: true,
      can_access_premium_templates: false
    },
    premium: {
      sites_limit: 1,
      guests_limit: -1, # unlimited
      ai_generations_limit: 50,
      storage_limit_mb: 500,
      can_use_custom_domain: true,
      can_use_gallery: true,
      can_use_cash_fund: true,
      show_watermark: false,
      can_access_premium_templates: true
    },
    # B2B Plans
    pro: {
      sites_limit: -1, # unlimited
      guests_limit: -1,
      ai_generations_limit: 500,
      storage_limit_mb: 5000,
      can_use_custom_domain: true,
      can_use_gallery: true,
      can_use_cash_fund: true,
      show_watermark: false,
      can_access_premium_templates: true,
      is_white_label: true,
      has_priority_support: true
    },
    pro_plus: {
      sites_limit: -1,
      guests_limit: -1,
      ai_generations_limit: -1, # unlimited
      storage_limit_mb: -1, # unlimited
      can_use_custom_domain: true,
      can_use_gallery: true,
      can_use_cash_fund: true,
      show_watermark: false,
      can_access_premium_templates: true,
      is_white_label: true,
      has_priority_support: true,
      has_crm: true,
      has_api_access: true,
      has_team_collaboration: true
    }
  }.freeze

  # Enums
  enum :role, { couple: 0, wedding_planner: 1, admin: 2 }
  enum :plan, { free: "free", premium: "premium", pro: "pro", pro_plus: "pro_plus" }
  enum :subscription_status, {
    none: "none",
    trialing: "trialing",
    active: "active",
    past_due: "past_due",
    canceled: "canceled",
    unpaid: "unpaid"
  }, prefix: :subscription

  # Associations
  has_many :sites, dependent: :destroy

  # Validations
  validates :email, presence: true, uniqueness: { case_sensitive: false }
  validates :jti, presence: true, uniqueness: true
  validates :plan, presence: true
  validates :company_name, presence: true, if: :wedding_planner?
  validates :phone, format: { with: /\A[\d\s\-+()]+\z/, allow_blank: true }

  # Callbacks
  before_validation :generate_jti, on: :create
  before_validation :set_default_limits, on: :create

  # Scopes
  scope :couples, -> { where(role: :couple) }
  scope :wedding_planners, -> { where(role: :wedding_planner) }
  scope :with_active_subscription, -> { where(subscription_status: [ :active, :trialing ]) }

  # ========== User Type Methods ==========

  # B2C users (couples getting married)
  def b2c?
    couple?
  end

  # B2B users (wedding planners)
  def b2b?
    wedding_planner?
  end

  # ========== Plan & Limits Methods ==========

  def plan_config
    PLANS[plan.to_sym] || PLANS[:free]
  end

  def can_create_site?
    return true if admin?
    return true if sites_limit.negative? # unlimited

    sites.count < sites_limit
  end

  def sites_remaining
    return Float::INFINITY if sites_limit.negative?

    [ sites_limit - sites.count, 0 ].max
  end

  def can_use_ai?
    return true if admin?
    return true if ai_generations_limit.negative? # unlimited

    ai_generations_used < ai_generations_limit
  end

  def ai_generations_remaining
    return Float::INFINITY if ai_generations_limit.negative?

    [ ai_generations_limit - ai_generations_used, 0 ].max
  end

  def increment_ai_usage!
    increment!(:ai_generations_used)
  end

  def reset_ai_usage!
    update!(ai_generations_used: 0)
  end

  def storage_used_mb
    # Calculate total storage used across all sites
    # This could be based on uploaded images/files
    sites.joins(:gallery_images).sum("gallery_images.file_size_bytes") / 1_000_000.0
  rescue StandardError
    0
  end

  def can_upload?(file_size_mb)
    return true if admin?
    return true if storage_limit_mb.negative? # unlimited

    (storage_used_mb + file_size_mb) <= storage_limit_mb
  end

  def storage_remaining_mb
    return Float::INFINITY if storage_limit_mb.negative?

    [ storage_limit_mb - storage_used_mb, 0 ].max
  end

  # ========== Subscription Methods ==========

  def has_active_subscription?
    subscription_active? || subscription_trialing?
  end

  def subscription_expired?
    return false if subscription_ends_at.nil?

    subscription_ends_at < Time.current
  end

  def trial_expired?
    return false if trial_ends_at.nil?

    trial_ends_at < Time.current
  end

  def trial_days_remaining
    return 0 if trial_ends_at.nil? || trial_expired?

    ((trial_ends_at - Time.current) / 1.day).ceil
  end

  def start_trial!(days: 14)
    update!(
      subscription_status: :trialing,
      trial_ends_at: days.days.from_now
    )
  end

  def upgrade_plan!(new_plan)
    plan_limits = PLANS[new_plan.to_sym]
    return false unless plan_limits

    update!(
      plan: new_plan,
      sites_limit: plan_limits[:sites_limit],
      guests_limit: plan_limits[:guests_limit],
      ai_generations_limit: plan_limits[:ai_generations_limit],
      storage_limit_mb: plan_limits[:storage_limit_mb],
      can_use_custom_domain: plan_limits[:can_use_custom_domain],
      can_use_gallery: plan_limits[:can_use_gallery],
      can_use_cash_fund: plan_limits[:can_use_cash_fund],
      show_watermark: plan_limits[:show_watermark],
      can_access_premium_templates: plan_limits[:can_access_premium_templates],
      is_white_label: plan_limits[:is_white_label] || false,
      has_priority_support: plan_limits[:has_priority_support] || false,
      has_crm: plan_limits[:has_crm] || false,
      has_api_access: plan_limits[:has_api_access] || false,
      has_team_collaboration: plan_limits[:has_team_collaboration] || false
    )
  end

  # ========== Feature Check Methods ==========

  def guests_limit_reached?(site)
    return false if guests_limit.negative? # unlimited

    site.guests.count >= guests_limit
  end

  def guests_remaining(site)
    return Float::INFINITY if guests_limit.negative?

    [ guests_limit - site.guests.count, 0 ].max
  end

  # ========== Wedding Planner Methods ==========

  def total_guests_count
    return 0 unless wedding_planner?

    sites.joins(:guests).count
  end

  def total_confirmed_guests_count
    return 0 unless wedding_planner?

    sites.joins(:guests).where(guests: { rsvp_status: :confirmed }).count
  end

  def upcoming_weddings
    return Site.none unless wedding_planner?

    sites.where("wedding_date >= ?", Date.current).order(:wedding_date)
  end

  # Class methods
  def self.find_by_jwt(token)
    return nil if token.blank?

    begin
      secret = ENV.fetch("DEVISE_JWT_SECRET_KEY", Rails.application.credentials.secret_key_base)
      decoded = JWT.decode(token, secret, true, { algorithm: "HS256" })
      payload = decoded.first

      find_by(jti: payload["jti"])
    rescue JWT::DecodeError, JWT::ExpiredSignature
      nil
    end
  end

  private

  def generate_jti
    self.jti ||= SecureRandom.uuid
  end

  def set_default_limits
    self.plan ||= "free"
    limits = plan_config

    self.sites_limit ||= limits[:sites_limit]
    self.guests_limit ||= limits[:guests_limit]
    self.ai_generations_limit ||= limits[:ai_generations_limit]
    self.storage_limit_mb ||= limits[:storage_limit_mb]
    self.ai_generations_used ||= 0

    # Feature flags
    self.can_use_custom_domain = limits[:can_use_custom_domain] if can_use_custom_domain.nil?
    self.can_use_gallery = limits[:can_use_gallery] if can_use_gallery.nil?
    self.can_use_cash_fund = limits[:can_use_cash_fund] if can_use_cash_fund.nil?
    self.show_watermark = limits[:show_watermark] if show_watermark.nil?
    self.can_access_premium_templates = limits[:can_access_premium_templates] if can_access_premium_templates.nil?
    self.is_white_label = limits[:is_white_label] || false if is_white_label.nil?
    self.has_priority_support = limits[:has_priority_support] || false if has_priority_support.nil?
    self.has_crm = limits[:has_crm] || false if has_crm.nil?
    self.has_api_access = limits[:has_api_access] || false if has_api_access.nil?
    self.has_team_collaboration = limits[:has_team_collaboration] || false if has_team_collaboration.nil?
  end
end
