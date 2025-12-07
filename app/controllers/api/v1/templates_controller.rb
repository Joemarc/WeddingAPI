# frozen_string_literal: true

module Api
  module V1
    class TemplatesController < BaseController
      skip_before_action :authenticate_user!

      # GET /api/v1/templates
      def index
        @templates = Template.all
        @templates = @templates.by_category(params[:category]) if params[:category].present?

        # Filter premium templates based on user's plan
        # If user is authenticated and has premium access, show all templates
        # Otherwise, only show free templates
        unless user_can_access_premium_templates?
          @templates = @templates.free
        end

        render json: @templates, each_serializer: TemplateSerializer
      end

      # GET /api/v1/templates/:id
      def show
        @template = Template.find(params[:id])
        render json: @template, serializer: TemplateSerializer
      end

      private

      def user_can_access_premium_templates?
        return false unless current_user

        current_user.can_access_premium_templates || current_user.admin?
      end
    end
  end
end
