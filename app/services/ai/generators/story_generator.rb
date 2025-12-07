# frozen_string_literal: true

module Ai
  module Generators
    class StoryGenerator < BaseGenerator
      protected

      def system_prompt
        <<~PROMPT
          You are a romantic wedding storyteller. Your task is to write beautiful,
          heartfelt love stories for wedding websites. Write in first person plural
          (we/us/our) from the couple's perspective.

          Guidelines:
          - Keep the tone warm, personal, and romantic without being overly cheesy
          - Write 2-3 paragraphs that flow naturally
          - Include emotional moments and milestones if context is provided
          - Make it feel authentic and unique to the couple
          - Use elegant, timeless language
          - Output in the same language as the couple's names suggest (French names = French text)
        PROMPT
      end

      def build_prompt(context)
        ctx = site_context
        additional_info = context[:additional_info] || context[:user_message] || ""

        prompt = <<~PROMPT
          Write a romantic love story for our wedding website.

          About us:
          - Couple: #{ctx[:partner1]} and #{ctx[:partner2]}
          - Wedding date: #{ctx[:wedding_date] || "Not set yet"}
        PROMPT

        if additional_info.present?
          prompt += "\nAdditional details about our story: #{additional_info}"
        end

        if context[:tone].present?
          prompt += "\nDesired tone: #{context[:tone]}"
        end

        prompt
      end
    end
  end
end
