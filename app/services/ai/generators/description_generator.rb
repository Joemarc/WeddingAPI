# frozen_string_literal: true

module Ai
  module Generators
    class DescriptionGenerator < BaseGenerator
      attr_reader :target_type, :target

      def initialize(site:, target_type:, target: nil, provider: nil)
        super(site: site, provider: provider)
        @target_type = target_type.to_sym
        @target = target
      end

      protected

      def system_prompt
        case target_type
        when :event
          event_system_prompt
        when :location
          location_system_prompt
        when :accommodation
          accommodation_system_prompt
        else
          generic_system_prompt
        end
      end

      def build_prompt(context)
        case target_type
        when :event
          build_event_prompt(context)
        when :location
          build_location_prompt(context)
        when :accommodation
          build_accommodation_prompt(context)
        else
          build_generic_prompt(context)
        end
      end

      private

      def event_system_prompt
        <<~PROMPT
          You are writing descriptions for wedding events. Create warm, informative
          descriptions that help guests know what to expect.

          Guidelines:
          - Keep it concise (1-2 sentences)
          - Include practical details when available
          - Match the formality to the event type
          - Output in the same language as the event name suggests
        PROMPT
      end

      def location_system_prompt
        <<~PROMPT
          You are writing descriptions for wedding venues. Create evocative, helpful
          descriptions that give guests a sense of the place.

          Guidelines:
          - Keep it concise (2-3 sentences)
          - Mention atmosphere or notable features if context allows
          - Be practical about logistics when relevant
          - Output in the same language as the location name suggests
        PROMPT
      end

      def accommodation_system_prompt
        <<~PROMPT
          You are writing descriptions for wedding accommodations. Create helpful
          descriptions that assist guests in choosing where to stay.

          Guidelines:
          - Keep it concise (1-2 sentences)
          - Mention proximity to venue if known
          - Highlight amenities if provided
          - Output in the same language as the accommodation name suggests
        PROMPT
      end

      def generic_system_prompt
        <<~PROMPT
          You are writing descriptions for wedding website content. Create warm,
          appropriate descriptions that enhance the guest experience.

          Guidelines:
          - Keep it concise and relevant
          - Match the tone to the wedding style
          - Be helpful and informative
        PROMPT
      end

      def build_event_prompt(context)
        event = target
        return "Describe a wedding event." unless event

        <<~PROMPT
          Write a brief description for this wedding event:
          - Event: #{event.name}
          - Time: #{event.starts_at&.strftime("%H:%M")} - #{event.ends_at&.strftime("%H:%M") || "Open"}
          - Location: #{event.location&.name || "TBD"}
          - Dress code: #{event.dress_code || "Not specified"}
          #{context[:additional_info].present? ? "\nAdditional info: #{context[:additional_info]}" : ""}
        PROMPT
      end

      def build_location_prompt(context)
        location = target
        return "Describe a wedding venue." unless location

        <<~PROMPT
          Write a brief description for this wedding venue:
          - Name: #{location.name}
          - Address: #{location.address}, #{location.city}
          - Type: #{location.location_type}
          #{context[:additional_info].present? ? "\nAdditional info: #{context[:additional_info]}" : ""}
        PROMPT
      end

      def build_accommodation_prompt(context)
        accommodation = target
        return "Describe wedding accommodation options." unless accommodation

        <<~PROMPT
          Write a brief description for this accommodation:
          - Name: #{accommodation.name}
          - Address: #{accommodation.address}, #{accommodation.city}
          - Website: #{accommodation.website || "Not provided"}
          #{context[:additional_info].present? ? "\nAdditional info: #{context[:additional_info]}" : ""}
        PROMPT
      end

      def build_generic_prompt(context)
        "Write a brief, appropriate description for wedding website content. #{context[:additional_info]}"
      end
    end
  end
end
