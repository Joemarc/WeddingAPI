# frozen_string_literal: true

module Api
  module V1
    class LocationsController < BaseController
      before_action :set_site, only: [ :index, :create ]
      before_action :set_location, only: [ :show, :update, :destroy ]

      # GET /api/v1/sites/:site_id/locations
      def index
        authorize @site, :show?
        @locations = @site.locations
        render json: @locations, each_serializer: LocationSerializer
      end

      # GET /api/v1/locations/:id
      def show
        authorize @location.site, :show?
        render json: @location, serializer: LocationSerializer
      end

      # POST /api/v1/sites/:site_id/locations
      def create
        authorize @site, :update?
        @location = @site.locations.build(location_params)

        if @location.save
          render json: @location, serializer: LocationSerializer, status: :created
        else
          render json: { errors: @location.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # PUT /api/v1/locations/:id
      def update
        authorize @location.site, :update?

        if @location.update(location_params)
          render json: @location, serializer: LocationSerializer
        else
          render json: { errors: @location.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # DELETE /api/v1/locations/:id
      def destroy
        authorize @location.site, :update?
        @location.destroy
        head :no_content
      end

      private

      def set_site
        @site = Site.find(params[:site_id])
      end

      def set_location
        @location = Location.find(params[:id])
      end

      def location_params
        params.require(:location).permit(
          :name, :location_type, :address, :city, :postal_code, :country,
          :lat, :lng, :place_id, :description, :image_url
        )
      end
    end
  end
end
