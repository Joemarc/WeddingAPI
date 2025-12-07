# frozen_string_literal: true

# AI Provider Configuration
Rails.application.configure do
  # Default AI provider: :claude or :openai
  config.x.ai.default_provider = ENV.fetch("AI_DEFAULT_PROVIDER", "claude").to_sym

  # Claude (Anthropic) configuration
  config.x.ai.claude = {
    api_key: ENV.fetch("ANTHROPIC_API_KEY", nil),
    model: ENV.fetch("CLAUDE_MODEL", "claude-sonnet-4-20250514"),
    max_tokens: ENV.fetch("CLAUDE_MAX_TOKENS", 4096).to_i
  }

  # OpenAI configuration
  config.x.ai.openai = {
    api_key: ENV.fetch("OPENAI_API_KEY", nil),
    model: ENV.fetch("OPENAI_MODEL", "gpt-4o"),
    max_tokens: ENV.fetch("OPENAI_MAX_TOKENS", 4096).to_i
  }

  # Rate limiting
  config.x.ai.rate_limit = {
    requests_per_minute: ENV.fetch("AI_RATE_LIMIT_RPM", 60).to_i,
    tokens_per_minute: ENV.fetch("AI_RATE_LIMIT_TPM", 100_000).to_i
  }

  # Streaming configuration
  config.x.ai.streaming = {
    enabled: ENV.fetch("AI_STREAMING_ENABLED", "true") == "true",
    chunk_delay_ms: ENV.fetch("AI_STREAM_CHUNK_DELAY", 0).to_i
  }
end
