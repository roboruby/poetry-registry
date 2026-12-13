# frozen_string_literal: true

module Community
  module LiquidGlassMenu
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(align: :center) do |menu|
          menu.with_trigger { "More" }
          menu.with_item { "Save to library" }
          menu.with_item { "Share" }
          menu.with_sub do |sub|
            sub.with_trigger { "Move to" }
            sub.with_item { "Favourites" }
            sub.with_item { "Archive" }
          end
          menu.with_separator
          menu.with_item(variant: :destructive) { "Delete" }
        end
      end

      def view_menu
        render_component(align: :center, content_class: "min-w-56") do |menu|
          menu.with_trigger { "View" }
          menu.with_group do |group|
            group.with_label { "Show" }
            group.with_checkbox_item(checked: true) { "Sidebar" }
            group.with_checkbox_item { "Preview" }
          end
          menu.with_separator
          menu.with_group do |group|
            group.with_label { "Sort by" }
            group.with_radio_group(value: "name") do |sort|
              sort.with_radio_item(value: "name") { "Name" }
              sort.with_radio_item(value: "size") { "Size" }
            end
          end
          menu.with_separator
          menu.with_item(shortcut: "⌘R") { "Refresh" }
        end
      end

      def above_quick
        render_component(side: :top, align: :center, tempo: :quick) do |menu|
          menu.with_trigger { "Open above" }
          menu.with_item { "Rename" }
          menu.with_item(disabled: true) { "Archive" }
        end
      end

      def disabled
        render_component(disabled: true) do |menu|
          menu.with_trigger { "More" }
          menu.with_item { "Rename" }
        end
      end
    end
  end
end
