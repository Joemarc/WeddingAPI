# frozen_string_literal: true

module Ai
  module Generators
    class WebsiteGenerator < BaseGenerator
      SECTIONS = %w[hero story couple events location gallery rsvp faq footer].freeze

      def call(context: {}, stream: false, &block)
        sections_to_generate = context[:sections] || SECTIONS
        style_preferences = context[:style_preferences] || {}

        if stream && block_given?
          generate_streaming(sections_to_generate, style_preferences, &block)
        else
          generate_full(sections_to_generate, style_preferences)
        end
      end

      def generate_section(section_name, context: {})
        prompt = build_section_prompt(section_name, context)
        system = section_system_prompt(section_name)

        result = provider.generate(prompt: prompt, system_prompt: system)
        extract_code(result)
      end

      protected

      def system_prompt
        <<~PROMPT
          You are an expert wedding website designer and frontend developer.
          You create beautiful, romantic, and responsive wedding websites using HTML and CSS.

          Guidelines:
          - Generate clean, semantic HTML5
          - Use modern CSS (flexbox, grid, CSS variables)
          - Make designs fully responsive (mobile-first)
          - Include elegant animations and transitions
          - Use the couple's color palette and fonts
          - Ensure accessibility (ARIA labels, semantic elements)
          - Output in the same language as the couple's content

          Always wrap your code in appropriate markdown code blocks:
          ```html for HTML
          ```css for CSS
        PROMPT
      end

      def build_prompt(context)
        ctx = site_context
        style = context[:style_preferences] || {}

        <<~PROMPT
          Generate a complete wedding website for #{ctx[:partner1]} & #{ctx[:partner2]}.

          Wedding Details:
          - Date: #{ctx[:wedding_date] || "TBD"}
          - Time: #{ctx[:wedding_time] || "TBD"}
          - Story: #{site.story || "No story provided"}
          - Message: #{site.message || "No message provided"}

          Design Requirements:
          - Primary Color: #{style[:primary_color] || site.custom_colors&.dig("primary") || "#2C3E50"}
          - Secondary Color: #{style[:secondary_color] || site.custom_colors&.dig("secondary") || "#ECF0F1"}
          - Accent Color: #{style[:accent_color] || site.custom_colors&.dig("accent") || "#C9A959"}
          - Heading Font: #{style[:heading_font] || site.custom_fonts&.dig("heading") || "Playfair Display"}
          - Body Font: #{style[:body_font] || site.custom_fonts&.dig("body") || "Lato"}
          - Style: #{style[:style] || site.template&.category || "elegant"}

          #{context[:additional_instructions]}

          Generate a complete, beautiful wedding website with all sections.
        PROMPT
      end

      private

      def generate_streaming(sections, style_preferences, &block)
        full_html = ""
        full_css = ""

        block.call({ type: "start", message: "Starting website generation..." })

        sections.each_with_index do |section, index|
          block.call({
            type: "progress",
            section: section,
            current: index + 1,
            total: sections.length
          })

          result = generate_section(section, context: { style_preferences: style_preferences })

          full_html += result[:html] + "\n"
          full_css += result[:css] + "\n"

          block.call({
            type: "section_complete",
            section: section,
            html: result[:html],
            css: result[:css]
          })
        end

        block.call({ type: "complete" })

        { html: full_html, css: full_css }
      end

      def generate_full(sections, style_preferences)
        prompt = build_prompt(context: { style_preferences: style_preferences })
        result = provider.generate(prompt: prompt, system_prompt: system_prompt)
        extract_code(result)
      end

      def build_section_prompt(section_name, context)
        ctx = site_context
        style = context[:style_preferences] || {}

        base_prompt = <<~PROMPT
          Generate the #{section_name.upcase} section for a wedding website.

          Couple: #{ctx[:partner1]} & #{ctx[:partner2]}
          Wedding Date: #{ctx[:wedding_date] || "TBD"}

          Colors:
          - Primary: #{style[:primary_color] || site.custom_colors&.dig("primary") || "#2C3E50"}
          - Secondary: #{style[:secondary_color] || site.custom_colors&.dig("secondary") || "#ECF0F1"}
          - Accent: #{style[:accent_color] || site.custom_colors&.dig("accent") || "#C9A959"}

          Fonts:
          - Heading: #{style[:heading_font] || site.custom_fonts&.dig("heading") || "Playfair Display"}
          - Body: #{style[:body_font] || site.custom_fonts&.dig("body") || "Lato"}

        PROMPT

        base_prompt + section_specific_prompt(section_name, ctx)
      end

      def section_specific_prompt(section_name, ctx)
        case section_name
        when "hero"
          <<~PROMPT
            Create a stunning hero section with:
            - Large, beautiful background (use placeholder gradient or pattern)
            - Couple names prominently displayed
            - Wedding date
            - Countdown timer placeholder
            - Smooth scroll indicator
          PROMPT
        when "story"
          <<~PROMPT
            Create the love story section with:
            - The couple's story: #{site.story || "Their beautiful love story..."}
            - Timeline or elegant text layout
            - Photo placeholders
            - Romantic styling
          PROMPT
        when "couple"
          <<~PROMPT
            Create a section introducing the couple:
            - Photo placeholders for each partner
            - Names: #{ctx[:partner1]} and #{ctx[:partner2]}
            - Brief descriptions
            - Elegant layout (side by side or cards)
          PROMPT
        when "events"
          events_info = site.events.map do |e|
            "- #{e.name}: #{e.starts_at&.strftime("%H:%M")} at #{e.location&.name || "TBD"}"
          end.join("\n")

          <<~PROMPT
            Create the events/schedule section with:
            #{events_info.presence || "- Ceremony\n- Cocktail\n- Reception"}
            - Timeline or card layout
            - Icons for each event type
            - Time and location for each
          PROMPT
        when "location"
          locations_info = site.locations.map do |l|
            "- #{l.name}: #{l.address}, #{l.city}"
          end.join("\n")

          <<~PROMPT
            Create the location/venue section with:
            #{locations_info.presence || "- Venue details"}
            - Map placeholder
            - Address and directions
            - Venue photos placeholder
          PROMPT
        when "gallery"
          <<~PROMPT
            Create a photo gallery section with:
            - Grid or masonry layout
            - Placeholder images
            - Lightbox-ready structure
            - Elegant hover effects
          PROMPT
        when "rsvp"
          <<~PROMPT
            Create an RSVP form section with:
            - Name fields
            - Email field
            - Attendance confirmation (Yes/No/Maybe)
            - Plus one option
            - Dietary requirements
            - Message field
            - Submit button
            - Elegant form styling
          PROMPT
        when "faq"
          faqs_info = site.faqs.map do |f|
            "Q: #{f.question}\nA: #{f.answer}"
          end.join("\n\n")

          <<~PROMPT
            Create a FAQ section with:
            #{faqs_info.presence || "Common wedding questions"}
            - Accordion or card layout
            - Expandable answers
            - Search-friendly structure
          PROMPT
        when "footer"
          <<~PROMPT
            Create a footer section with:
            - Couple names
            - Wedding date
            - Social links placeholders
            - Contact information
            - Copyright
          PROMPT
        else
          "Create an elegant #{section_name} section appropriate for a wedding website."
        end
      end

      def section_system_prompt(section_name)
        <<~PROMPT
          You are generating the #{section_name} section of a wedding website.

          Requirements:
          - Generate ONLY the HTML for this section (wrapped in a <section> tag with id="#{section_name}")
          - Generate ONLY the CSS for this section (scoped with ##{section_name})
          - Use CSS variables for colors: var(--color-primary), var(--color-secondary), var(--color-accent)
          - Use CSS variables for fonts: var(--font-heading), var(--font-body)
          - Make it fully responsive
          - Include smooth animations

          Output format:
          ```html
          <section id="#{section_name}">
            <!-- Your HTML here -->
          </section>
          ```

          ```css
          ##{section_name} {
            /* Your CSS here */
          }
          ```
        PROMPT
      end

      def extract_code(text)
        html_match = text.match(/```html\s*([\s\S]*?)```/i)
        css_match = text.match(/```css\s*([\s\S]*?)```/i)

        {
          html: html_match ? html_match[1].strip : "",
          css: css_match ? css_match[1].strip : "",
          raw: text
        }
      end
    end
  end
end
