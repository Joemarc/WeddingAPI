# frozen_string_literal: true

module Api
  module V1
    class AiController < BaseController
      before_action :set_site
      before_action :check_ai_limit, except: [ :conversations ]

      # POST /api/v1/sites/:site_id/ai/generate
      def generate
        authorize @site, :update?

        GenerateContentJob.perform_later(
          site_id: @site.id,
          user_id: current_user.id,
          generation_type: params[:type],
          context: generation_context,
          stream: params[:stream] != false
        )

        render json: {
          status: "processing",
          message: "Generation started. Listen to WebSocket for updates.",
          channel: "site_generation_#{@site.id}"
        }, status: :accepted
      end

      # POST /api/v1/sites/:site_id/ai/generate-sync
      def generate_sync
        authorize @site, :update?

        generator_class = generator_for(params[:type])

        unless generator_class
          return render json: { error: "Unknown generation type" }, status: :bad_request
        end

        generator = generator_class.new(site: @site)
        result = generator.call(context: generation_context)

        update_site_field(params[:type], result)

        render json: {
          status: "complete",
          type: params[:type],
          result: result
        }
      rescue Ai::BaseProvider::Error => e
        render json: { error: e.message }, status: :service_unavailable
      end

      # POST /api/v1/sites/:site_id/ai/chat
      def chat
        authorize @site, :update?

        AiChatJob.perform_later(
          site_id: @site.id,
          user_id: current_user.id,
          message: params[:message],
          target_field: params[:target_field]
        )

        render json: {
          status: "processing",
          message: "Chat message received. Listen to WebSocket for response.",
          channel: "live_preview_#{@site.id}"
        }, status: :accepted
      end

      # POST /api/v1/sites/:site_id/ai/refine
      def refine
        authorize @site, :update?

        RefineContentJob.perform_later(
          site_id: @site.id,
          user_id: current_user.id,
          field: params[:field],
          current_content: params[:current_content],
          instructions: params[:instructions]
        )

        render json: {
          status: "processing",
          message: "Refinement started. Listen to WebSocket for updates.",
          channel: "site_generation_#{@site.id}"
        }, status: :accepted
      end

      # POST /api/v1/sites/:site_id/ai/suggest
      def suggest
        authorize @site, :update?

        generator_class = generator_for(params[:field])

        unless generator_class
          return render json: { error: "Unknown field type" }, status: :bad_request
        end

        generator = generator_class.new(site: @site)
        result = generator.call(context: generation_context)

        render json: {
          field: params[:field],
          suggestion: result
        }
      rescue Ai::BaseProvider::Error => e
        render json: { error: e.message }, status: :service_unavailable
      end

      # GET /api/v1/sites/:site_id/ai/conversations
      def conversations
        authorize @site, :show?

        if @site.respond_to?(:ai_conversations)
          conversations = @site.ai_conversations.order(created_at: :asc).limit(50)

          render json: {
            conversations: conversations.map do |c|
              {
                id: c.id,
                role: c.role,
                content: c.content,
                target_field: c.target_field,
                created_at: c.created_at
              }
            end
          }
        else
          render json: { conversations: [] }
        end
      end

      private

      def set_site
        @site = Site.find(params[:site_id])
      end

      def generation_context
        params.permit(:tone, :additional_info, :style_preference, :count, topics: []).to_h.symbolize_keys
      end

      def generator_for(type)
        {
          "story" => Ai::Generators::StoryGenerator,
          "message" => Ai::Generators::MessageGenerator,
          "design" => Ai::Generators::DesignGenerator,
          "faqs" => Ai::Generators::FaqGenerator
        }[type.to_s]
      end

      def update_site_field(type, content)
        case type.to_s
        when "story"
          @site.update!(story: content)
        when "message"
          @site.update!(message: content)
        when "design"
          if content.is_a?(Hash)
            @site.update!(
              custom_colors: content["colors"],
              custom_fonts: content["fonts"]
            )
          end
        when "faqs"
          create_faqs(content) if content.is_a?(Array)
        end
      end

      def create_faqs(faqs_data)
        faqs_data.each_with_index do |faq, index|
          @site.faqs.find_or_create_by!(question: faq["question"]) do |f|
            f.answer = faq["answer"]
            f.position = @site.faqs.count + index
          end
        end
      end

      def check_ai_limit
        return if current_user.can_use_ai?

        render json: {
          error: "AI generation limit reached",
          limit: current_user.ai_generations_limit,
          used: current_user.ai_generations_used,
          upgrade_required: true
        }, status: :forbidden
      end
    end
  end
end
