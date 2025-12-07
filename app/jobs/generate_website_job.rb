# frozen_string_literal: true

class GenerateWebsiteJob < ApplicationJob
  queue_as :ai_generation

  def perform(site_id:, user_id:, options: {})
    site = Site.find(site_id)
    user = User.find(user_id)
    broadcaster = Ai::Broadcaster.new(site)

    # Check AI limit (website generation counts as one usage)
    unless user.can_use_ai?
      broadcaster.error("AI generation limit reached. Please upgrade your plan.")
      return
    end

    broadcaster.progress("Starting website generation...", 0)

    builder = WebsiteBuilderService.new(site)

    sections = options[:sections] || Ai::Generators::WebsiteGenerator::SECTIONS
    total_sections = sections.length

    html_parts = []
    css_parts = []

    sections.each_with_index do |section, index|
      progress = ((index + 1).to_f / total_sections * 100).round

      broadcaster.progress("Generating #{section} section...", progress)

      begin
        result = builder.generate_section(section, options.symbolize_keys)
        html_parts << result[:html]
        css_parts << result[:css]

        broadcaster.chunk(
          { section: section, html: result[:html], css: result[:css] }.to_json,
          "website_section"
        )
      rescue StandardError => e
        Rails.logger.error("[GenerateWebsiteJob] Error generating #{section}: #{e.message}")
        broadcaster.error("Error generating #{section}: #{e.message}")
      end
    end

    full_html = html_parts.join("\n")
    full_css = css_parts.join("\n")
    full_page = builder.build_full_page(full_html, full_css)

    site.update!(
      generated_html: full_html,
      generated_css: full_css,
      generated_full_page: full_page,
      website_generated_at: Time.current,
      website_generated_by: builder.send(:ai_available?) ? "ai" : "template"
    )

    # Increment AI usage after successful website generation
    user.increment_ai_usage!

    broadcaster.complete({
      html: full_html,
      css: full_css,
      full_page: full_page,
      generated_by: site.website_generated_by
    })
  rescue StandardError => e
    Rails.logger.error("[GenerateWebsiteJob Error] #{e.class}: #{e.message}")

    broadcaster = Ai::Broadcaster.new(Site.find(site_id))
    broadcaster.error(e.message)
  end
end
