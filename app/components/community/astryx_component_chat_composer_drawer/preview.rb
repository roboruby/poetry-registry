# frozen_string_literal: true

module Community
  module AstryxComponentChatComposerDrawer
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(count: 2, label: "Attachments") { "design-spec.pdf  api-schema.json" }
      end

      def collapsed
        render_component(count: 2, label: "Attachments", collapsed: true) { "design-spec.pdf  api-schema.json" }
      end

      def without_toggle
        render_component { "Context the composer always shows" }
      end
    end
  end
end
