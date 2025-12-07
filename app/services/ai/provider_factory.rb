# frozen_string_literal: true

module Ai
  class ProviderFactory
    PROVIDERS = {
      claude: ClaudeProvider,
      openai: OpenaiProvider
    }.freeze

    class << self
      def for(provider_name = nil)
        provider = (provider_name || default_provider).to_sym
        provider_class = PROVIDERS[provider]

        raise BaseProvider::ConfigurationError, "Unknown AI provider: #{provider}" unless provider_class

        validate_configuration!(provider)
        provider_class.new
      end

      def available_providers
        PROVIDERS.keys.select { |p| configured?(p) }
      end

      def configured?(provider_name)
        config = Rails.application.config.x.ai.send(provider_name)
        config[:api_key].present?
      rescue NoMethodError
        false
      end

      private

      def default_provider
        Rails.application.config.x.ai.default_provider
      end

      def validate_configuration!(provider)
        return if configured?(provider)

        raise BaseProvider::ConfigurationError,
              "#{provider.to_s.titleize} API key is not configured. " \
              "Please set the appropriate environment variable."
      end
    end
  end
end
