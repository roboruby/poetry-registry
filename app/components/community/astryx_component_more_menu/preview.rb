# frozen_string_literal: true

module Community
  module AstryxComponentMoreMenu
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component do |menu|
          menu.with_item { "Edit" }
          menu.with_item { "Duplicate" }
          menu.with_item { "Delete" }
        end
      end

      def secondary
        render_component(variant: :secondary, label: "Document actions") do |menu|
          menu.with_item { "Edit" }
          menu.with_separator
          menu.with_item(variant: :destructive) { "Delete" }
        end
      end

      def disabled
        render_component(disabled: true) do |menu|
          menu.with_item { "Edit" }
        end
      end
    end
  end
end
