# frozen_string_literal: true

module Community
  module CultUiAiInstructions
    class Preview < Poetry::Core::Preview::Base
      INSTRUCTIONS = [
        { id: "concise", title: "Be Concise", description: "Keep responses short and to the point",
          content: "Provide brief, focused responses. Avoid unnecessary elaboration unless specifically requested." },
        { id: "code-examples", title: "Include Code Examples", description: "Always include relevant code snippets",
          content: "When explaining technical concepts, always include working code examples." },
        { id: "accessibility", title: "Consider Accessibility", description: "Ensure solutions are accessible to all users" }
      ].freeze

      def default
        render_component(instructions: INSTRUCTIONS, value: %w[concise])
      end

      def none_active
        render_component(instructions: INSTRUCTIONS, label: "Rules")
      end

      def in_a_form
        render_component(instructions: INSTRUCTIONS, value: %w[concise accessibility], name: "instructions")
      end
    end
  end
end
