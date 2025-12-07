# frozen_string_literal: true

module Ai
  class ClaudeProvider < BaseProvider
    def initialize
      super
      @client = Anthropic::Client.new(access_token: config.claude[:api_key])
      @model = config.claude[:model]
      @max_tokens = config.claude[:max_tokens]
    end

    def generate(prompt:, system_prompt: nil, context: {}, max_tokens: nil)
      messages = build_messages(prompt, system_prompt, context)

      response = @client.messages(
        model: @model,
        max_tokens: max_tokens || @max_tokens,
        system: system_prompt,
        messages: messages
      )

      extract_content(response)
    rescue Anthropic::Error => e
      handle_anthropic_error(e)
    end

    def stream(prompt:, system_prompt: nil, context: {}, max_tokens: nil, &block)
      messages = build_messages(prompt, system_prompt, context)
      full_content = ""

      @client.messages(
        model: @model,
        max_tokens: max_tokens || @max_tokens,
        system: system_prompt,
        messages: messages,
        stream: proc { |event|
          if event["type"] == "content_block_delta"
            chunk = event.dig("delta", "text") || ""
            full_content += chunk
            block.call(chunk) if block_given?
          end
        }
      )

      full_content
    rescue Anthropic::Error => e
      handle_anthropic_error(e)
    end

    private

    def extract_content(response)
      response.dig("content", 0, "text") || ""
    end

    def handle_anthropic_error(error)
      case error
      when Anthropic::RateLimitError
        raise RateLimitError, "Rate limit exceeded. Please try again later."
      else
        handle_error(error)
      end
    end
  end
end
