# frozen_string_literal: true

class GenerateSectionJob < ApplicationJob
  queue_as :ai_generation

  def perform(site_id:, user_id:, section:, instructions: nil, options: {})
    site = Site.find(site_id)
    broadcaster = Ai::Broadcaster.new(site)

    broadcaster.progress("Regenerating #{section} section...", 0)

    # Build context with instructions
    context = options.symbolize_keys.merge(
      additional_instructions: instructions
    )

    builder = WebsiteBuilderService.new(site)
    result = builder.generate_section(section, context)

    broadcaster.progress("Section generated, updating website...", 80)

    # Update site's generated HTML/CSS with new section
    update_site_section(site, section, result, builder)

    broadcaster.complete({
      section: section,
      html: result[:html],
      css: result[:css]
    })
  rescue StandardError => e
    Rails.logger.error("[GenerateSectionJob Error] #{e.class}: #{e.message}")

    broadcaster = Ai::Broadcaster.new(Site.find(site_id))
    broadcaster.error(e.message)
  end

  private

  def update_site_section(site, section, result, builder)
    # Parse existing HTML and CSS to update just this section
    existing_html = site.generated_html || ""
    existing_css = site.generated_css || ""

    # Replace section in HTML
    section_regex = /<section\s+id=["']#{section}["'][^>]*>[\s\S]*?<\/section>/i

    if existing_html.match?(section_regex)
      new_html = existing_html.gsub(section_regex, result[:html])
    else
      new_html = existing_html + "\n" + result[:html]
    end

    # Replace section CSS
    css_regex = /##{section}\s*\{[\s\S]*?\}(\s*##{section}[^{]*\{[\s\S]*?\})*/i

    if existing_css.match?(css_regex)
      new_css = existing_css.gsub(css_regex, result[:css])
    else
      new_css = existing_css + "\n" + result[:css]
    end

    full_page = builder.build_full_page(new_html, new_css)

    site.update!(
      generated_html: new_html,
      generated_css: new_css,
      generated_full_page: full_page,
      website_generated_at: Time.current
    )
  end
end
