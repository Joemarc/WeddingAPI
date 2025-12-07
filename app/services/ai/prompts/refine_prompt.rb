# frozen_string_literal: true

module Ai
  module Prompts
    class RefinePrompt < BasePrompt
      def system_prompt
        <<~PROMPT
          You are helping to refine content for a wedding website.
          The user will provide existing content and instructions for improvement.

          Guidelines:
          - Keep the same language as the original content
          - Maintain the warm, romantic tone appropriate for weddings
          - Apply the user's specific instructions while preserving the essence
          - Be concise and elegant
        PROMPT
      end

      def template
        <<~PROMPT
          Current content for "%<field>s":
          %<current_content>s

          Instructions for refinement:
          %<instructions>s

          Please provide the refined version of the content.
        PROMPT
      end
    end
  end
end
