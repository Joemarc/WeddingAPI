# frozen_string_literal: true

module Ai
  module Generators
    class BaseGenerator
      attr_reader :provider, :site

      def initialize(site:, provider: nil)
        @site = site
        @provider = Ai::ProviderFactory.for(provider)
      end

      def call(context: {}, stream: false, &block)
        prompt = build_prompt(context)
        system = system_prompt

        if stream && block_given?
          provider.stream(prompt: prompt, system_prompt: system, context: context, &block)
        else
          provider.generate(prompt: prompt, system_prompt: system, context: context)
        end
      end

      protected

      def system_prompt
        raise NotImplementedError, "Subclasses must implement #system_prompt"
      end

      def build_prompt(context)
        raise NotImplementedError, "Subclasses must implement #build_prompt"
      end

      def site_context
        {
          partner1: site.partner1_name,
          partner2: site.partner2_name,
          wedding_date: site.wedding_date&.strftime("%B %d, %Y"),
          wedding_time: site.wedding_time,
          template_category: site.template&.category,
          locations: site.locations.map { |l| { name: l.name, city: l.city } }
        }
      end
    end
  end
end
