# frozen_string_literal: true

module Community
  module LiquidGlassDropdownMenu
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component do |menu|
          menu.with_trigger { "Actions" }
          menu.with_item { "Rename" }
          menu.with_item { "Duplicate" }
          menu.with_separator
          menu.with_item(variant: :destructive) { "Delete" }
        end
      end

      def over_center
        render_component(over: :center) do |menu|
          menu.with_trigger { "Options" }
          menu.with_item { "Rename" }
          menu.with_item { "Share" }
        end
      end

      def over_edge_from_bottom
        render_component(over: :edge, from: :bottom, tempo: :quick) do |menu|
          menu.with_trigger { "Options" }
          menu.with_item { "Rename" }
          menu.with_item(disabled: true) { "Archive" }
        end
      end

      def disabled
        render_component(disabled: true) do |menu|
          menu.with_trigger { "Actions" }
          menu.with_item { "Rename" }
        end
      end
    end
  end
end
