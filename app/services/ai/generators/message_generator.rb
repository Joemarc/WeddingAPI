# frozen_string_literal: true

module Ai
  module Generators
    class MessageGenerator < BaseGenerator
      protected

      def system_prompt
        <<~PROMPT
          You are writing warm, welcoming messages for wedding websites. Your task
          is to create beautiful welcome messages that invite guests to celebrate
          with the couple.

          Guidelines:
          - Write in first person plural (we/us) from the couple's perspective
          - Keep it warm, inviting, and personal
          - Express joy and gratitude for the guests' presence
          - Keep it concise (1-2 paragraphs)
          - Match the tone to the wedding style if specified
          - Output in the same language as the couple's names suggest
        PROMPT
      end

      def build_prompt(context)
        ctx = site_context
        additional_info = context[:additional_info] || context[:user_message] || ""

        prompt = <<~PROMPT
          Write a welcoming message for our wedding website.

          About us:
          - Couple: #{ctx[:partner1]} and #{ctx[:partner2]}
          - Wedding date: #{ctx[:wedding_date] || "Not set yet"}
          - Wedding style: #{ctx[:template_category] || "Classic"}
        PROMPT

        if ctx[:locations].present? && ctx[:locations].first
          prompt += "\n- Location: #{ctx[:locations].first[:name]} in #{ctx[:locations].first[:city]}"
        end

        if additional_info.present?
          prompt += "\nAdditional context: #{additional_info}"
        end

        prompt
      end
    end
  end
end
