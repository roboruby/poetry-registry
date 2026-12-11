# frozen_string_literal: true

module Community
  module CultUiPromptLibrary
    class Preview < Poetry::Core::Preview::Base
      PROMPTS = [
        { id: "code-review", title: "Code Review", description: "Review code for best practices and potential issues",
          prompt: "Please review the following code for:\n- Best practices\n- Potential bugs", category: "Development" },
        { id: "write-tests", title: "Write Tests", description: "Generate unit tests for the given code",
          prompt: "Please write comprehensive unit tests for this code.", category: "Testing" },
        { id: "document", title: "Generate Documentation", description: "Create documentation for code or APIs",
          prompt: "Please generate documentation for this code.", category: "Documentation" }
      ].freeze

      def default
        render_component(prompts: PROMPTS)
      end

      def without_copy
        render_component(prompts: PROMPTS, copy: false, label: "Templates")
      end

      def with_custom
        render_component(prompts: PROMPTS + [
          { id: "mine", title: "Release Notes", description: "Draft notes for a release", prompt: "Write release notes.", custom: true }
        ])
      end
    end
  end
end
