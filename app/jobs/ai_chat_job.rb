# frozen_string_literal: true

class AiChatJob < ApplicationJob
  queue_as :ai_generation

  def perform(site_id:, user_id:, message:, target_field: nil)
    site = Site.find(site_id)
    user = User.find(user_id)
    broadcaster = LivePreviewBroadcaster.new(site)

    broadcaster.ai_typing(target_field)

    orchestrator = Ai::ChatOrchestrator.new(site, message, target_field)
    detected_field = orchestrator.target_field

    save_conversation(site, user, message, "user", detected_field)

    full_response = ""
    orchestrator.stream do |chunk|
      full_response += chunk
      broadcaster.ai_chunk(chunk, detected_field)
    end

    save_conversation(site, user, full_response, "assistant", detected_field)

    if orchestrator.should_update_field?
      update_site(site, detected_field, full_response, broadcaster)
      broadcaster.field_complete(detected_field, formatted_value(site, detected_field))
    end

    broadcaster.ai_complete
  rescue StandardError => e
    Rails.logger.error("[AiChatJob Error] #{e.class}: #{e.message}")
    broadcaster.ai_error(e.message)
  end

  private

  def save_conversation(site, user, content, role, field)
    return unless site.respond_to?(:ai_conversations)

    site.ai_conversations.create!(
      user: user,
      role: role,
      content: content,
      target_field: field
    )
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.warn("[AiChatJob] Could not save conversation: #{e.message}")
  end

  def update_site(site, field, content, broadcaster)
    case field
    when "design"
      update_design(site, content, broadcaster)
    when "story", "message"
      site.update!(field => content)
    when "faqs"
      update_faqs(site, content)
    end
  end

  def update_design(site, content, broadcaster)
    design = parse_design(content)
    return unless design

    site.update!(
      custom_colors: design["colors"],
      custom_fonts: design["fonts"]
    )

    broadcaster.design_update(
      colors: design["colors"],
      fonts: design["fonts"]
    )
  end

  def update_faqs(site, content)
    faqs = parse_faqs(content)
    return unless faqs

    faqs.each_with_index do |faq, index|
      site.faqs.find_or_create_by!(question: faq["question"]) do |f|
        f.answer = faq["answer"]
        f.position = site.faqs.count + index
      end
    end
  end

  def parse_design(content)
    json_match = content.match(/\{[\s\S]*\}/)
    return nil unless json_match

    JSON.parse(json_match[0])
  rescue JSON::ParserError
    nil
  end

  def parse_faqs(content)
    json_match = content.match(/\{[\s\S]*\}/)
    return nil unless json_match

    parsed = JSON.parse(json_match[0])
    parsed["faqs"]
  rescue JSON::ParserError
    nil
  end

  def formatted_value(site, field)
    case field
    when "design"
      { colors: site.custom_colors, fonts: site.custom_fonts }
    else
      site.send(field)
    end
  end
end
