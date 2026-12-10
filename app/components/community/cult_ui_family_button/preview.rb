# frozen_string_literal: true

module Community
  module CultUiFamilyButton
    class Preview < Poetry::Core::Preview::Base
      # Closed: a plus that opens a panel with a line of text.
      def default
        render_component do
          tag.p("Hello from the panel", class: "w-full px-4 pt-6 text-center text-sm text-white")
        end
      end

      # Rendered open, with its own names for the toggle.
      def expanded
        render_component(expanded: true, open_label: "Open menu", close_label: "Close menu") do
          tag.p("Hello from the panel", class: "w-full px-4 pt-6 text-center text-sm text-white")
        end
      end
    end
  end
end
