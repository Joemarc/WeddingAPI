# frozen_string_literal: true

class UserSerializer < ActiveModel::Serializer
  attributes :id, :email, :name, :avatar_url, :role, :created_at,
             :user_type, :company_info, :plan_info, :subscription_info, :limits, :features

  def created_at
    object.created_at.iso8601
  end

  # B2C or B2B user type
  def user_type
    object.b2b? ? "b2b" : "b2c"
  end

  # Wedding planner company info (B2B only)
  def company_info
    return nil unless object.b2b?

    {
      company_name: object.company_name,
      phone: object.phone,
      website: object.website,
      bio: object.bio
    }
  end

  # Current plan details
  def plan_info
    {
      plan: object.plan,
      features: plan_features
    }
  end

  # Subscription status
  def subscription_info
    {
      status: object.subscription_status,
      ends_at: object.subscription_ends_at&.iso8601,
      trial_ends_at: object.trial_ends_at&.iso8601,
      trial_days_remaining: object.trial_days_remaining,
      is_active: object.has_active_subscription?
    }
  end

  # Usage limits and remaining
  def limits
    {
      sites: {
        limit: object.sites_limit,
        used: object.sites.count,
        remaining: remaining_value(object.sites_remaining),
        can_create: object.can_create_site?
      },
      guests: {
        limit: object.guests_limit,
        is_unlimited: object.guests_limit.negative?
      },
      ai_generations: {
        limit: object.ai_generations_limit,
        used: object.ai_generations_used,
        remaining: remaining_value(object.ai_generations_remaining),
        can_use: object.can_use_ai?
      },
      storage_mb: {
        limit: object.storage_limit_mb,
        used: object.storage_used_mb.round(2),
        remaining: remaining_value(object.storage_remaining_mb)
      }
    }
  end

  # Feature flags for frontend
  def features
    {
      can_use_custom_domain: object.can_use_custom_domain,
      can_use_gallery: object.can_use_gallery,
      can_use_cash_fund: object.can_use_cash_fund,
      show_watermark: object.show_watermark,
      can_access_premium_templates: object.can_access_premium_templates,
      is_white_label: object.is_white_label,
      has_priority_support: object.has_priority_support,
      has_crm: object.has_crm,
      has_api_access: object.has_api_access,
      has_team_collaboration: object.has_team_collaboration
    }
  end

  private

  def plan_features
    case object.plan
    when "free"
      [
        "1 template basique",
        "50 invités max",
        "Watermark",
        "Support email"
      ]
    when "premium"
      [
        "Tous les templates",
        "Invités illimités",
        "Domaine personnalisé",
        "Galerie photos",
        "Cagnotte 0%",
        "Sans watermark",
        "Support email"
      ]
    when "pro"
      [
        "Sites illimités",
        "Tous les templates",
        "Invités illimités",
        "Domaine personnalisé",
        "Galerie photos",
        "Cagnotte 0%",
        "Sans watermark",
        "White-label",
        "Dashboard pro",
        "Support prioritaire"
      ]
    when "pro_plus"
      [
        "Tout le plan Pro",
        "CRM clients intégré",
        "Contrats et factures",
        "Collaboration équipe",
        "Accès API",
        "Support dédié"
      ]
    else
      []
    end
  end

  def remaining_value(value)
    value.infinite? ? "unlimited" : value
  end
end
