# frozen_string_literal: true

module Api
  module V1
    class UsersController < BaseController
      # GET /api/v1/me
      def me
        render json: current_user, serializer: UserSerializer
      end

      # PUT /api/v1/me
      def update
        if current_user.update(user_params)
          render json: current_user, serializer: UserSerializer
        else
          render json: { errors: current_user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # GET /api/v1/me/dashboard
      # Returns dashboard summary for wedding planners (B2B)
      def dashboard
        if current_user.b2b?
          render json: planner_dashboard
        else
          render json: couple_dashboard
        end
      end

      private

      def user_params
        permitted = [ :name, :avatar_url ]

        # B2B (wedding planner) can update company info
        if current_user.b2b?
          permitted += [ :company_name, :phone, :website, :bio ]
        end

        params.require(:user).permit(permitted)
      end

      def planner_dashboard
        {
          user_type: "b2b",
          summary: {
            total_sites: current_user.sites.count,
            upcoming_weddings: current_user.upcoming_weddings.count,
            total_guests: current_user.total_guests_count,
            confirmed_guests: current_user.total_confirmed_guests_count
          },
          upcoming_weddings: current_user.upcoming_weddings.limit(5).map do |site|
            {
              id: site.id,
              slug: site.slug,
              couple_names: site.couple_names,
              wedding_date: site.wedding_date,
              guests_count: site.guests.count,
              confirmed_count: site.guests.confirmed.count
            }
          end,
          limits: {
            sites: {
              used: current_user.sites.count,
              limit: current_user.sites_limit,
              remaining: remaining_value(current_user.sites_remaining)
            },
            ai_generations: {
              used: current_user.ai_generations_used,
              limit: current_user.ai_generations_limit,
              remaining: remaining_value(current_user.ai_generations_remaining)
            }
          },
          subscription: {
            status: current_user.subscription_status,
            plan: current_user.plan,
            trial_days_remaining: current_user.trial_days_remaining,
            is_active: current_user.has_active_subscription?
          }
        }
      end

      def couple_dashboard
        site = current_user.sites.first

        {
          user_type: "b2c",
          site: site ? site_summary(site) : nil,
          limits: {
            ai_generations: {
              used: current_user.ai_generations_used,
              limit: current_user.ai_generations_limit,
              remaining: remaining_value(current_user.ai_generations_remaining)
            }
          },
          subscription: {
            status: current_user.subscription_status,
            plan: current_user.plan,
            is_active: current_user.has_active_subscription?
          }
        }
      end

      def site_summary(site)
        {
          id: site.id,
          slug: site.slug,
          couple_names: site.couple_names,
          wedding_date: site.wedding_date,
          is_published: site.is_published,
          guests_count: site.guests.count,
          confirmed_count: site.guests.confirmed.count,
          website_generated: site.website_generated_at.present?
        }
      end

      def remaining_value(value)
        value.infinite? ? "unlimited" : value
      end
    end
  end
end
