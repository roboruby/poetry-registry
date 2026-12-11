# frozen_string_literal: true

module Community
  module AstryxComponentCommandPalette
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(inline: true) do |palette|
          %w[Home Settings Profile Dashboard Help].each { |name| palette.with_item(value: name.downcase) { name } }
        end
      end

      def grouped
        render_component(inline: true) do |palette|
          palette.with_group(heading: "Navigation") do |group|
            group.with_item(value: "home") { "Home" }
            group.with_item(value: "settings") { "Settings" }
          end
          palette.with_group(heading: "Actions") do |group|
            group.with_item(value: "new-file") { "New File" }
            group.with_item(value: "save") { "Save" }
          end
        end
      end

      def dialog
        render_component do |palette|
          palette.with_trigger(variant: :secondary) { "Open command palette" }
          palette.with_item(value: "home") { "Home" }
          palette.with_item(value: "settings") { "Settings" }
        end
      end
    end
  end
end
