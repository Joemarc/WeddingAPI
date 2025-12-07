# frozen_string_literal: true

module Api
  module V1
    class GuestsController < BaseController
      before_action :set_site, only: [ :index, :create, :import, :export ]
      before_action :set_guest, only: [ :show, :update, :destroy ]
      before_action :check_guests_limit, only: [ :create, :import ]

      # GET /api/v1/sites/:site_id/guests
      def index
        authorize @site, :show?

        @guests = @site.guests.includes(:guest_group, :site)
        @guests = @guests.where(rsvp_status: params[:status]) if params[:status].present?
        @guests = filter_by_search(@guests) if params[:q].present?

        @pagy, @guests = pagy(@guests.alphabetical)

        render json: {
          site: {
            id: @site.id,
            slug: @site.slug,
            couple_names: @site.couple_names,
            wedding_date: @site.wedding_date
          },
          guests: ActiveModelSerializers::SerializableResource.new(@guests, each_serializer: GuestSerializer),
          stats: guest_stats(@site),
          pagination: pagy_metadata(@pagy)
        }
      end

      # GET /api/v1/guests/all
      # Returns all guests across all user's sites, grouped by site
      def all
        sites = policy_scope(Site).includes(guests: :guest_group)

        grouped_guests = sites.map do |site|
          {
            site: {
              id: site.id,
              slug: site.slug,
              couple_names: site.couple_names,
              wedding_date: site.wedding_date
            },
            guests: ActiveModelSerializers::SerializableResource.new(
              site.guests.alphabetical,
              each_serializer: GuestSerializer
            ),
            stats: guest_stats(site)
          }
        end

        render json: {
          sites_count: sites.count,
          total_guests: sites.sum { |s| s.guests.count },
          data: grouped_guests
        }
      end

      # GET /api/v1/guests/:id
      def show
        authorize @guest
        render json: @guest, serializer: GuestSerializer
      end

      # POST /api/v1/sites/:site_id/guests
      def create
        authorize @site, :update?
        @guest = @site.guests.build(guest_params)

        if @guest.save
          render json: @guest, serializer: GuestSerializer, status: :created
        else
          render json: { errors: @guest.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # PUT /api/v1/guests/:id
      def update
        authorize @guest

        if @guest.update(guest_params)
          render json: @guest, serializer: GuestSerializer
        else
          render json: { errors: @guest.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # DELETE /api/v1/guests/:id
      def destroy
        authorize @guest
        @guest.destroy
        head :no_content
      end

      # POST /api/v1/sites/:site_id/guests/import
      def import
        authorize @site, :update?

        unless params[:file].present?
          render json: { error: "File is required" }, status: :bad_request
          return
        end

        result = GuestImportService.new(@site, params[:file]).call

        if result.success?
          render json: { imported: result.imported_count, skipped: result.skipped_count }
        else
          render json: { errors: result.errors }, status: :unprocessable_entity
        end
      end

      # GET /api/v1/sites/:site_id/guests/export
      def export
        authorize @site, :show?

        csv = GuestExportService.new(@site).to_csv
        send_data csv, filename: "guests-#{@site.slug}.csv", type: "text/csv"
      end

      private

      def set_site
        @site = Site.find(params[:site_id])
      end

      def set_guest
        @guest = Guest.find(params[:id])
      end

      def guest_params
        params.require(:guest).permit(
          :first_name, :last_name, :email, :phone,
          :guest_group_id, :dietary_requirements, :notes,
          :plus_one_allowed, :plus_one_name, :rsvp_status, :table_number
        )
      end

      def filter_by_search(guests)
        search_term = "%#{params[:q]}%"
        guests.where("first_name ILIKE ? OR last_name ILIKE ? OR email ILIKE ?",
                     search_term, search_term, search_term)
      end

      def guest_stats(site)
        guests = site.guests
        {
          total: guests.count,
          confirmed: guests.confirmed.count,
          pending: guests.pending.count,
          declined: guests.declined.count,
          maybe: guests.maybe.count,
          total_attending: guests.confirmed.sum(&:total_guests)
        }
      end

      def check_guests_limit
        return if current_user.guests_limit.negative? # unlimited

        if current_user.guests_limit_reached?(@site)
          render json: {
            error: "Limite de #{current_user.guests_limit} invités atteinte",
            code: "guests_limit_reached",
            upgrade_required: true,
            current_plan: current_user.plan
          }, status: :forbidden
        end
      end
    end
  end
end
