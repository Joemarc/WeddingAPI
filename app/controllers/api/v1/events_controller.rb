# frozen_string_literal: true

module Api
  module V1
    class EventsController < BaseController
      before_action :set_site, only: [ :index, :create ]
      before_action :set_event, only: [ :show, :update, :destroy ]

      # GET /api/v1/sites/:site_id/events
      def index
        authorize @site, :show?
        @events = @site.events.ordered.includes(:location)
        render json: @events, each_serializer: EventSerializer
      end

      # GET /api/v1/events/:id
      def show
        authorize @event.site, :show?
        render json: @event, serializer: EventSerializer
      end

      # POST /api/v1/sites/:site_id/events
      def create
        authorize @site, :update?
        @event = @site.events.build(event_params)

        if @event.save
          render json: @event, serializer: EventSerializer, status: :created
        else
          render json: { errors: @event.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # PUT /api/v1/events/:id
      def update
        authorize @event.site, :update?

        if @event.update(event_params)
          render json: @event, serializer: EventSerializer
        else
          render json: { errors: @event.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # DELETE /api/v1/events/:id
      def destroy
        authorize @event.site, :update?
        @event.destroy
        head :no_content
      end

      private

      def set_site
        @site = Site.find(params[:site_id])
      end

      def set_event
        @event = Event.find(params[:id])
      end

      def event_params
        params.require(:event).permit(
          :name, :location_id, :starts_at, :ends_at,
          :description, :dress_code, :position
        )
      end
    end
  end
end
