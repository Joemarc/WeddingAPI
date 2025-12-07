# frozen_string_literal: true

module Api
  module V1
    class RsvpsController < BaseController
      skip_before_action :authenticate_user!, only: [ :create ]
      before_action :set_site

      # GET /api/v1/sites/:site_id/rsvp/stats
      def stats
        authorize @site, :show?

        render json: {
          total: @site.guests.count,
          confirmed: @site.guests.confirmed.count,
          declined: @site.guests.declined.count,
          pending: @site.guests.pending.count,
          maybe: @site.guests.maybe.count,
          total_attending: calculate_total_attending
        }
      end

      # POST /api/v1/rsvp/:site_slug
      def create
        @site = Site.published.find_by!(slug: params[:site_slug])
        @guest = find_guest

        unless @guest
          render json: { error: "Guest not found" }, status: :not_found
          return
        end

        if @guest.update(rsvp_params)
          RsvpNotificationService.new(@guest).notify
          render json: { message: "RSVP submitted successfully", guest: GuestSerializer.new(@guest) }
        else
          render json: { errors: @guest.errors.full_messages }, status: :unprocessable_entity
        end
      end

      private

      def set_site
        @site = Site.find(params[:site_id]) if params[:site_id]
      end

      def find_guest
        if params[:guest_id]
          @site.guests.find_by(id: params[:guest_id])
        elsif params[:email]
          @site.guests.find_by(email: params[:email])
        end
      end

      def rsvp_params
        params.require(:rsvp).permit(
          :rsvp_status, :dietary_requirements, :notes, :plus_one_name
        )
      end

      def calculate_total_attending
        confirmed_guests = @site.guests.confirmed
        base_count = confirmed_guests.count
        plus_ones = confirmed_guests.where(plus_one_allowed: true).where.not(plus_one_name: [ nil, "" ]).count
        base_count + plus_ones
      end
    end
  end
end
