# frozen_string_literal: true

module Ai
  class BaseProvider
    class Error < StandardError; end
    class ConfigurationError < Error; end
    class RateLimitError < Error; end
    class ApiError < Error; end

    attr_reader :config

    def initialize
      @config = Rails.application.config.x.ai
    end

    def generate(prompt:, system_prompt: nil, context: {}, max_tokens: nil)
      raise NotImplementedError, "Subclasses must implement #generate"
    end

    def stream(prompt:, system_prompt: nil, context: {}, max_tokens: nil, &block)
      raise NotImplementedError, "Subclasses must implement #stream"
    end

    protected

    def build_messages(prompt, system_prompt, context)
      messages = []

      if context[:conversation_history].present?
        messages.concat(context[:conversation_history])
      end

      messages << { role: "user", content: prompt }
      messages
    end

    def handle_error(error)
      Rails.logger.error("[AI Provider Error] #{error.class}: #{error.message}")
      raise ApiError, error.message
    end
  end
end
