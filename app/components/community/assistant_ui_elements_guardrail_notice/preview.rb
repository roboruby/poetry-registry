# frozen_string_literal: true

module Community
  module AssistantUiElementsGuardrailNotice
    class Preview < Poetry::Core::Preview::Base
      def with_pick
        render_component(title: "Can't share a private address", policy: "privacy.pii",
                         explanation: "This asks for a private person's home address.",
                         alternatives: [ "Find the business's public contact page" ], pick_url: "/guardrails/7/pick")
      end

      def plain
        render_component(title: "Output withheld", policy: "ip.verbatim",
                         explanation: "The generated code matched a licensed source too closely to show.")
      end
    end
  end
end
