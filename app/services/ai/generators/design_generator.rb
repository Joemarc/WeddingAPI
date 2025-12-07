# frozen_string_literal: true

module Ai
  module Generators
    class DesignGenerator < BaseGenerator
      AVAILABLE_FONTS = {
        heading: [
          "Playfair Display", "Cormorant Garamond", "Libre Baskerville",
          "Dancing Script", "Amatic SC", "Montserrat", "Josefin Sans",
          "Great Vibes", "Cinzel", "Abril Fatface"
        ],
        body: [
          "Lato", "Open Sans", "Roboto", "Source Sans Pro", "Nunito",
          "Quicksand", "Raleway", "Work Sans", "Poppins", "Inter"
        ]
      }.freeze

      protected

      def system_prompt
        <<~PROMPT
          You are a wedding design expert specializing in color palettes and typography.
          Your task is to suggest beautiful, cohesive design combinations for wedding websites.

          Guidelines:
          - Suggest colors as hex codes
          - Primary color: main brand color (for headers, buttons)
          - Secondary color: background or accent (for sections, cards)
          - Accent color: highlights (for links, special elements)
          - Ensure good contrast and accessibility
          - Match the design to the wedding style/mood
          - Font suggestions must be from Google Fonts

          Available heading fonts: #{AVAILABLE_FONTS[:heading].join(", ")}
          Available body fonts: #{AVAILABLE_FONTS[:body].join(", ")}

          You must respond in valid JSON format only, with this exact structure:
          {
            "colors": {
              "primary": "#hexcode",
              "secondary": "#hexcode",
              "accent": "#hexcode"
            },
            "fonts": {
              "heading": "Font Name",
              "body": "Font Name"
            },
            "reasoning": "Brief explanation of why these choices work"
          }
        PROMPT
      end

      def build_prompt(context)
        ctx = site_context
        user_request = context[:user_message] || context[:style_preference] || ""

        prompt = <<~PROMPT
          Suggest a design (colors and fonts) for a wedding website.

          Wedding details:
          - Couple: #{ctx[:partner1]} and #{ctx[:partner2]}
          - Current template style: #{ctx[:template_category] || "Not specified"}
        PROMPT

        if user_request.present?
          prompt += "\nUser request: #{user_request}"
        end

        if context[:current_colors].present?
          prompt += "\nCurrent colors: #{context[:current_colors].to_json}"
        end

        prompt
      end

      def call(context: {}, stream: false, &block)
        result = super(context: context, stream: false)

        begin
          parsed = JSON.parse(result)
          validate_design!(parsed)
          parsed
        rescue JSON::ParserError
          extract_json_from_text(result)
        end
      end

      private

      def validate_design!(design)
        design["colors"]&.each do |key, value|
          unless value.match?(/^#[0-9A-Fa-f]{6}$/)
            raise "Invalid hex color: #{value}"
          end
        end

        if design.dig("fonts", "heading") && !AVAILABLE_FONTS[:heading].include?(design["fonts"]["heading"])
          design["fonts"]["heading"] = AVAILABLE_FONTS[:heading].first
        end

        if design.dig("fonts", "body") && !AVAILABLE_FONTS[:body].include?(design["fonts"]["body"])
          design["fonts"]["body"] = AVAILABLE_FONTS[:body].first
        end
      end

      def extract_json_from_text(text)
        json_match = text.match(/\{[\s\S]*\}/)
        if json_match
          parsed = JSON.parse(json_match[0])
          validate_design!(parsed)
          parsed
        else
          default_design
        end
      rescue JSON::ParserError
        default_design
      end

      def default_design
        {
          "colors" => { "primary" => "#2C3E50", "secondary" => "#ECF0F1", "accent" => "#C9A959" },
          "fonts" => { "heading" => "Playfair Display", "body" => "Lato" },
          "reasoning" => "Default elegant design applied"
        }
      end
    end
  end
end
