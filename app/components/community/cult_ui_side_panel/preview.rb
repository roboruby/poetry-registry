# frozen_string_literal: true

module Community
  module CultUiSidePanel
    class Preview < Poetry::Core::Preview::Base
      # Closed: the header row only.
      def default
        render_component(id: "side-panel-closed") do |panel|
          panel.with_header { "Notes" }
          "The panel's content."
        end
      end

      # Rendered open.
      def open
        render_component(id: "side-panel-open", open: true) do |panel|
          panel.with_header { "Notes" }
          "The panel's content."
        end
      end
    end
  end
end
