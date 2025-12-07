# frozen_string_literal: true

class GenerateContentJob < ApplicationJob
  queue_as :ai_generation

  GENERATOR_MAP = {
    "story" => Ai::Generators::StoryGenerator,
    "message" => Ai::Generators::MessageGenerator,
    "design" => Ai::Generators::DesignGenerator,
    "faqs" => Ai::Generators::FaqGenerator
  }.freeze

  def perform(site_id:, user_id:, generation_type:, context: {}, stream: true)
    site = Site.find(site_id)
    user = User.find(user_id)
    broadcaster = Ai::Broadcaster.new(site)

    # Check AI limit again (in case it changed since request)
    unless user.can_use_ai?
      broadcaster.error("AI generation limit reached. Please upgrade your plan.")
      return
    end

    broadcaster.progress("Starting #{generation_type} generation...", 0)

    generator_class = GENERATOR_MAP[generation_type.to_s]

    unless generator_class
      broadcaster.error("Unknown generation type: #{generation_type}")
      return
    end

    generator = generator_class.new(site: site)

    if stream && streamable?(generation_type)
      full_content = ""
      generator.call(context: context.symbolize_keys, stream: true) do |chunk|
        full_content += chunk
        broadcaster.chunk(chunk, generation_type)
      end

      update_site_field(site, generation_type, full_content)
      broadcaster.complete(full_content, generation_type)
    else
      result = generator.call(context: context.symbolize_keys)
      update_site_field(site, generation_type, result)
      broadcaster.complete(result, generation_type)
    end

    # Increment AI usage after successful generation
    user.increment_ai_usage!
  rescue StandardError => e
    Rails.logger.error("[GenerateContentJob Error] #{e.class}: #{e.message}")
    broadcaster.error(e.message)
  end

  private

  def streamable?(generation_type)
    %w[story message].include?(generation_type.to_s)
  end

  def update_site_field(site, generation_type, content)
    case generation_type.to_s
    when "story"
      site.update!(story: content)
    when "message"
      site.update!(message: content)
    when "design"
      if content.is_a?(Hash)
        site.update!(
          custom_colors: content["colors"],
          custom_fonts: content["fonts"]
        )
      end
    when "faqs"
      create_faqs(site, content) if content.is_a?(Array)
    end
  end

  def create_faqs(site, faqs_data)
    faqs_data.each_with_index do |faq, index|
      site.faqs.find_or_create_by!(question: faq["question"]) do |f|
        f.answer = faq["answer"]
        f.position = site.faqs.count + index
      end
    end
  end
end
