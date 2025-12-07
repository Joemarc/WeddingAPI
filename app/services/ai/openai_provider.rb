# frozen_string_literal: true

module Ai
  class OpenaiProvider < BaseProvider
    def initialize
      super
      @client = OpenAI::Client.new(access_token: config.openai[:api_key])
      @model = config.openai[:model]
      @max_tokens = config.openai[:max_tokens]
    end

    def generate(prompt:, system_prompt: nil, context: {}, max_tokens: nil)
      messages = build_openai_messages(prompt, system_prompt, context)

      response = @client.chat(
        parameters: {
          model: @model,
          max_tokens: max_tokens || @max_tokens,
          messages: messages
        }
      )

      extract_content(response)
    rescue OpenAI::Error => e
      handle_openai_error(e)
    end

    def stream(prompt:, system_prompt: nil, context: {}, max_tokens: nil, &block)
      messages = build_openai_messages(prompt, system_prompt, context)
      full_content = ""

      @client.chat(
        parameters: {
          model: @model,
          max_tokens: max_tokens || @max_tokens,
          messages: messages,
          stream: proc { |chunk, _bytesize|
            content = chunk.dig("choices", 0, "delta", "content")
            if content
              full_content += content
              block.call(content) if block_given?
            end
          }
        }
      )

      full_content
    rescue OpenAI::Error => e
      handle_openai_error(e)
    end

    private

    def build_openai_messages(prompt, system_prompt, context)
      messages = []

      messages << { role: "system", content: system_prompt } if system_prompt

      if context[:conversation_history].present?
        messages.concat(context[:conversation_history])
      end

      messages << { role: "user", content: prompt }
      messages
    end

    def extract_content(response)
      response.dig("choices", 0, "message", "content") || ""
    end

    def handle_openai_error(error)
      if error.message.include?("Rate limit")
        raise RateLimitError, "Rate limit exceeded. Please try again later."
      else
        handle_error(error)
      end
    end
  end
end
