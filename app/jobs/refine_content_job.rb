# frozen_string_literal: true

class RefineContentJob < ApplicationJob
  queue_as :ai_generation

  def perform(site_id:, user_id:, field:, current_content:, instructions:)
    site = Site.find(site_id)
    broadcaster = Ai::Broadcaster.new(site)

    broadcaster.progress("Refining #{field}...", 0)

    provider = Ai::ProviderFactory.for

    system_prompt = <<~PROMPT
      You are helping to refine content for a wedding website.
      The user will provide existing content and instructions for improvement.
      Keep the same language as the original content.
      Maintain the warm, romantic tone appropriate for weddings.
      Apply the user's specific instructions while preserving the essence of the content.
    PROMPT

    prompt = <<~PROMPT
      Current content for "#{field}":
      #{current_content}

      Instructions for refinement:
      #{instructions}

      Please provide the refined version of the content.
    PROMPT

    full_content = ""
    provider.stream(prompt: prompt, system_prompt: system_prompt) do |chunk|
      full_content += chunk
      broadcaster.chunk(chunk, field)
    end

    update_field(site, field, full_content)
    broadcaster.complete(full_content, field)
  rescue StandardError => e
    Rails.logger.error("[RefineContentJob Error] #{e.class}: #{e.message}")
    broadcaster.error(e.message)
  end

  private

  def update_field(site, field, content)
    if site.respond_to?("#{field}=")
      site.update!(field => content)
    end
  end
end
