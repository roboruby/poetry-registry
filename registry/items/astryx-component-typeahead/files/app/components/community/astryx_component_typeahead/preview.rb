# frozen_string_literal: true

module Community
  module AstryxComponentTypeahead
    class Preview < Poetry::Core::Preview::Base
      FRUITS = %w[Apple Banana Cherry Date Elderberry Fig Grape Honeydew].map { |name| { id: name.downcase, label: name } }.freeze

      def default
        render_component(id: "preview-fruit", name: "fruit", label: "Fruit", placeholder: "Search fruits...", items: FRUITS)
      end

      def chosen
        render_component(id: "preview-fruit-chosen", name: "fruit", label: "Fruit", items: FRUITS, value: "cherry")
      end

      def error
        render_component(id: "preview-office", label: "Office", placeholder: "Search offices...", items: FRUITS,
                         status: :error, status_message: "Please select an office location")
      end

      def disabled
        render_component(id: "preview-locked", label: "Assignee", items: FRUITS, value: "fig", disabled: true,
                         disabled_message: "You need the Editor role to change this")
      end
    end
  end
end
