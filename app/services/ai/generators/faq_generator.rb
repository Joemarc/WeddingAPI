# frozen_string_literal: true

module Ai
  module Generators
    class FaqGenerator < BaseGenerator
      protected

      def system_prompt
        <<~PROMPT
          You are a wedding planning expert. Your task is to generate helpful FAQ
          entries for wedding websites that anticipate common guest questions.

          Guidelines:
          - Generate practical, commonly asked questions
          - Provide clear, helpful answers
          - Consider logistics, dress code, gifts, accommodations
          - Keep answers concise but informative
          - Output in the same language as the couple's names suggest

          You must respond in valid JSON format only, with this exact structure:
          {
            "faqs": [
              { "question": "Question text?", "answer": "Answer text." },
              { "question": "Question text?", "answer": "Answer text." }
            ]
          }
        PROMPT
      end

      def build_prompt(context)
        ctx = site_context
        num_faqs = context[:count] || 5

        prompt = <<~PROMPT
          Generate #{num_faqs} FAQs for a wedding website.

          Wedding details:
          - Couple: #{ctx[:partner1]} and #{ctx[:partner2]}
          - Date: #{ctx[:wedding_date] || "Not set"}
        PROMPT

        if ctx[:locations].present? && ctx[:locations].first
          loc = ctx[:locations].first
          prompt += "\n- Venue: #{loc[:name]} in #{loc[:city]}"
        end

        if site.events.any?
          events_info = site.events.map { |e| "#{e.name} (#{e.dress_code || 'No dress code specified'})" }.join(", ")
          prompt += "\n- Events: #{events_info}"
        end

        if context[:topics].present?
          prompt += "\nFocus on these topics: #{context[:topics].join(", ")}"
        end

        prompt
      end

      def call(context: {}, stream: false, &block)
        result = super(context: context, stream: false)

        begin
          parsed = JSON.parse(result)
          parsed["faqs"] || []
        rescue JSON::ParserError
          extract_faqs_from_text(result)
        end
      end

      private

      def extract_faqs_from_text(text)
        json_match = text.match(/\{[\s\S]*\}/)
        if json_match
          parsed = JSON.parse(json_match[0])
          parsed["faqs"] || []
        else
          []
        end
      rescue JSON::ParserError
        []
      end
    end
  end
end
