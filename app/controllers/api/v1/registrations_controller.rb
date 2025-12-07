# frozen_string_literal: true

module Api
  module V1
    class RegistrationsController < Devise::RegistrationsController
      respond_to :json

      # Disable session storage for API
      skip_before_action :verify_authenticity_token, raise: false

      # Override to prevent Devise from trying to sign in the user (which requires sessions)
      def sign_up(_resource_name, _resource)
        # Do nothing - we don't want to sign in via session for API
        # The JWT token will be returned in the response header instead
      end

      private

      def respond_with(resource, _opts = {})
        if resource.persisted?
          # Generate JWT token for the new user
          token = generate_jwt_token(resource)

          # Set the Authorization header with the token
          response.headers["Authorization"] = "Bearer #{token}"

          render json: {
            user: UserSerializer.new(resource).as_json,
            token: token,
            message: "Signed up successfully."
          }, status: :created
        else
          render json: {
            errors: resource.errors.full_messages
          }, status: :unprocessable_entity
        end
      end

      def generate_jwt_token(user)
        secret = ENV.fetch("DEVISE_JWT_SECRET_KEY", Rails.application.credentials.secret_key_base)
        payload = {
          sub: user.id,
          jti: user.jti,
          exp: 7.days.from_now.to_i
        }
        JWT.encode(payload, secret, "HS256")
      end

      def sign_up_params
        permitted = [ :email, :password, :password_confirmation, :name, :role ]

        # B2B (wedding planner) specific fields
        if params.dig(:user, :role) == "wedding_planner"
          permitted += [ :company_name, :phone, :website, :bio ]
        end

        params.require(:user).permit(permitted)
      end

      def build_resource(hash = {})
        super

        # Set default role to couple (B2C) if not specified
        resource.role ||= :couple

        if resource.role.to_s == "wedding_planner"
          # B2B: Wedding planners get 14-day trial of Pro plan
          apply_pro_plan_features(resource)
          resource.subscription_status = "trialing"
          resource.trial_ends_at = 14.days.from_now
        else
          # B2C: Couples start with free plan
          apply_free_plan_features(resource)
        end
      end

      def apply_free_plan_features(user)
        config = User::PLANS[:free]
        user.plan = "free"
        user.sites_limit = config[:sites_limit]
        user.guests_limit = config[:guests_limit]
        user.ai_generations_limit = config[:ai_generations_limit]
        user.storage_limit_mb = config[:storage_limit_mb]
        user.can_use_custom_domain = config[:can_use_custom_domain]
        user.can_use_gallery = config[:can_use_gallery]
        user.can_use_cash_fund = config[:can_use_cash_fund]
        user.show_watermark = config[:show_watermark]
        user.can_access_premium_templates = config[:can_access_premium_templates]
      end

      def apply_pro_plan_features(user)
        config = User::PLANS[:pro]
        user.plan = "pro"
        user.sites_limit = config[:sites_limit]
        user.guests_limit = config[:guests_limit]
        user.ai_generations_limit = config[:ai_generations_limit]
        user.storage_limit_mb = config[:storage_limit_mb]
        user.can_use_custom_domain = config[:can_use_custom_domain]
        user.can_use_gallery = config[:can_use_gallery]
        user.can_use_cash_fund = config[:can_use_cash_fund]
        user.show_watermark = config[:show_watermark]
        user.can_access_premium_templates = config[:can_access_premium_templates]
        user.is_white_label = config[:is_white_label]
        user.has_priority_support = config[:has_priority_support]
      end
    end
  end
end
