# frozen_string_literal: true

module Api
  module V1
    class AccommodationsController < BaseController
      before_action :set_site, only: [ :index, :create ]
      before_action :set_accommodation, only: [ :show, :update, :destroy ]

      # GET /api/v1/sites/:site_id/accommodations
      def index
        authorize @site, :show?
        @accommodations = @site.accommodations.ordered
        render json: @accommodations
      end

      # GET /api/v1/accommodations/:id
      def show
        authorize @accommodation.site, :show?
        render json: @accommodation
      end

      # POST /api/v1/sites/:site_id/accommodations
      def create
        authorize @site, :update?
        @accommodation = @site.accommodations.build(accommodation_params)

        if @accommodation.save
          render json: @accommodation, status: :created
        else
          render json: { errors: @accommodation.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # PUT /api/v1/accommodations/:id
      def update
        authorize @accommodation.site, :update?

        if @accommodation.update(accommodation_params)
          render json: @accommodation
        else
          render json: { errors: @accommodation.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # DELETE /api/v1/accommodations/:id
      def destroy
        authorize @accommodation.site, :update?
        @accommodation.destroy
        head :no_content
      end

      private

      def set_site
        @site = Site.find(params[:site_id])
      end

      def set_accommodation
        @accommodation = Accommodation.find(params[:id])
      end

      def accommodation_params
        params.require(:accommodation).permit(
          :name, :address, :website, :phone, :price_range,
          :description, :image_url, :promo_code, :position
        )
      end
    end
  end
end
