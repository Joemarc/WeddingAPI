# frozen_string_literal: true

module Api
  module V1
    class PaymentsController < BaseController
      # POST /api/v1/payments/upgrade-premium
      # B2C: Upgrade to Premium plan (69€ one-time)
      def upgrade_premium
        unless current_user.b2c?
          render json: { error: "Cette action est réservée aux couples" }, status: :forbidden
          return
        end

        if current_user.premium?
          render json: { error: "Vous êtes déjà Premium" }, status: :unprocessable_entity
          return
        end

        site = params[:site_id] ? current_user.sites.find(params[:site_id]) : nil
        session = StripeCheckoutService.new(
          current_user,
          plan_type: StripeCheckoutService::B2C_PREMIUM,
          site: site
        ).create_session

        render json: { checkout_url: session.url }
      rescue Stripe::StripeError => e
        render json: { error: e.message }, status: :unprocessable_entity
      end

      # POST /api/v1/payments/subscribe-pro
      # B2B: Subscribe to Pro plan (49€/month)
      def subscribe_pro
        unless current_user.b2b?
          render json: { error: "Cette action est réservée aux wedding planners" }, status: :forbidden
          return
        end

        if current_user.has_active_subscription? && !current_user.subscription_trialing?
          render json: { error: "Vous avez déjà un abonnement actif" }, status: :unprocessable_entity
          return
        end

        session = StripeCheckoutService.new(
          current_user,
          plan_type: StripeCheckoutService::B2B_PRO
        ).create_session

        render json: { checkout_url: session.url }
      rescue Stripe::StripeError => e
        render json: { error: e.message }, status: :unprocessable_entity
      end

      # POST /api/v1/payments/subscribe-pro-plus
      # B2B: Subscribe to Pro+ plan (99€/month)
      def subscribe_pro_plus
        unless current_user.b2b?
          render json: { error: "Cette action est réservée aux wedding planners" }, status: :forbidden
          return
        end

        session = StripeCheckoutService.new(
          current_user,
          plan_type: StripeCheckoutService::B2B_PRO_PLUS
        ).create_session

        render json: { checkout_url: session.url }
      rescue Stripe::StripeError => e
        render json: { error: e.message }, status: :unprocessable_entity
      end

      # POST /api/v1/payments/cancel-subscription
      # B2B: Cancel subscription (access continues until period end)
      def cancel_subscription
        unless current_user.b2b?
          render json: { error: "Cette action est réservée aux wedding planners" }, status: :forbidden
          return
        end

        unless current_user.stripe_subscription_id.present?
          render json: { error: "Aucun abonnement actif" }, status: :unprocessable_entity
          return
        end

        # Cancel at period end (user keeps access until then)
        subscription = Stripe::Subscription.update(
          current_user.stripe_subscription_id,
          { cancel_at_period_end: true }
        )

        current_user.update!(
          subscription_status: "canceled",
          subscription_ends_at: Time.at(subscription.current_period_end)
        )

        render json: {
          message: "Abonnement annulé",
          access_until: current_user.subscription_ends_at.iso8601
        }
      rescue Stripe::StripeError => e
        render json: { error: e.message }, status: :unprocessable_entity
      end

      # POST /api/v1/payments/reactivate-subscription
      # B2B: Reactivate a canceled subscription (before period end)
      def reactivate_subscription
        unless current_user.b2b?
          render json: { error: "Cette action est réservée aux wedding planners" }, status: :forbidden
          return
        end

        unless current_user.stripe_subscription_id.present?
          render json: { error: "Aucun abonnement à réactiver" }, status: :unprocessable_entity
          return
        end

        # Reactivate by setting cancel_at_period_end to false
        Stripe::Subscription.update(
          current_user.stripe_subscription_id,
          { cancel_at_period_end: false }
        )

        current_user.update!(
          subscription_status: "active",
          subscription_ends_at: nil
        )

        render json: { message: "Abonnement réactivé" }
      rescue Stripe::StripeError => e
        render json: { error: e.message }, status: :unprocessable_entity
      end

      # GET /api/v1/payments/billing-portal
      # Redirect to Stripe Customer Portal for subscription management
      def billing_portal
        unless current_user.stripe_customer_id.present?
          render json: { error: "Aucun compte de facturation" }, status: :unprocessable_entity
          return
        end

        session = Stripe::BillingPortal::Session.create(
          customer: current_user.stripe_customer_id,
          return_url: "#{frontend_url}/app/settings/billing"
        )

        render json: { portal_url: session.url }
      rescue Stripe::StripeError => e
        render json: { error: e.message }, status: :unprocessable_entity
      end

      # Legacy endpoints (kept for backwards compatibility)

      # POST /api/v1/payments/create-checkout
      def create_checkout
        site = current_user.sites.find(params[:site_id])
        authorize site, :update?

        # Redirect to appropriate upgrade flow based on user type
        if current_user.b2c?
          session = StripeCheckoutService.new(
            current_user,
            plan_type: StripeCheckoutService::B2C_PREMIUM,
            site: site
          ).create_session
        else
          session = StripeCheckoutService.new(
            current_user,
            plan_type: StripeCheckoutService::B2B_PRO
          ).create_session
        end

        render json: { checkout_url: session.url }
      rescue Stripe::StripeError => e
        render json: { error: e.message }, status: :unprocessable_entity
      end

      # GET /api/v1/payments/status/:site_id
      def status
        site = current_user.sites.find(params[:site_id])
        authorize site, :show?

        # For B2C premium users or B2B with active subscription, site is considered "paid"
        is_paid = current_user.premium? ||
                  (current_user.b2b? && current_user.has_active_subscription?) ||
                  current_user.admin?

        render json: {
          is_paid: is_paid,
          plan: current_user.plan,
          can_publish: is_paid
        }
      end

      private

      def frontend_url
        ENV.fetch("FRONTEND_URL", "http://localhost:5173")
      end
    end
  end
end
