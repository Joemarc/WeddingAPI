# frozen_string_literal: true

module Ai
  module Prompts
    class BasePrompt
      def render(variables = {})
        format(template, **variables)
      end

      def system_prompt
        raise NotImplementedError, "Subclasses must implement #system_prompt"
      end

      def template
        raise NotImplementedError, "Subclasses must implement #template"
      end
    end
  end
end
