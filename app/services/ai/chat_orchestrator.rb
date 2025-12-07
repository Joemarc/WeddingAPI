# frozen_string_literal: true

module Ai
  class ChatOrchestrator
    INTENTS = {
      story: /story|love story|how we met|notre histoire|rencontre|journey/i,
      message: /message|welcome|greeting|invite|bienvenue|accueil/i,
      design: /color|colour|font|design|theme|style|vibrant|dark|light|couleur|police/i,
      faqs: /faq|question|q&a|questions/i
    }.freeze

    attr_reader :site, :message, :target_field, :provider

    def initialize(site, message, target_field = nil, provider: nil)
      @site = site
      @message = message
      @target_field = target_field || detect_intent
      @provider = Ai::ProviderFactory.for(provider)
    end

    def stream(&block)
      if target_field && generator_class
        generator = generator_class.new(site: site)
        generator.call(context: { user_message: message }, stream: true, &block)
      else
        conversational_response(&block)
      end
    end

    def should_update_field?
      target_field.present? && generator_class.present?
    end

    private

    def detect_intent
      INTENTS.each do |field, pattern|
        return field.to_s if message.match?(pattern)
      end
      nil
    end

    def generator_class
      {
        "story" => Generators::StoryGenerator,
        "message" => Generators::MessageGenerator,
        "design" => Generators::DesignGenerator,
        "faqs" => Generators::FaqGenerator
      }[target_field.to_s]
    end

    def conversational_response(&block)
      system_prompt = <<~PROMPT
        You are a helpful wedding website assistant. You're helping #{site.partner1_name} and #{site.partner2_name}
        create and customize their wedding website.

        You can help with:
        - Writing their love story
        - Creating welcome messages
        - Suggesting design choices (colors and fonts)
        - Generating FAQ entries
        - General wedding website advice

        Be warm, friendly, and supportive. Keep responses concise.
        Respond in the same language as the user's message.
      PROMPT

      provider.stream(prompt: message, system_prompt: system_prompt, &block)
    end
  end
end
