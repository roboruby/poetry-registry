# frozen_string_literal: true

module Community
  module AstryxComponentOutline
    class Preview < Poetry::Core::Preview::Base
      ITEMS = [
        { id: "overview", label: "Overview", level: 2 },
        { id: "installation", label: "Installation", level: 2 },
        { id: "theming", label: "Theming", level: 2 },
        { id: "tokens", label: "Tokens", level: 3 },
        { id: "accessibility", label: "Accessibility", level: 2 }
      ].freeze

      def default = render_component(items: ITEMS)
      def controlled = render_component(items: ITEMS, active_id: "theming", density: :compact)

      def from_headings
        render_component(from: "#article", scroll_container: "#article-pane", offset: 64, scroll_on_click: false,
                         label: "On this page")
      end
    end
  end
end
