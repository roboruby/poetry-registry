# frozen_string_literal: true

module Community
  module ReuiAutocomplete
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(name: "tag", label: "Tag", placeholder: "Search items",
                         items: %w[Feature Fix Bug Docs Internal Mobile], class: "max-w-xs")
      end

      def buttons_and_highlight
        render_component(name: "tag", label: "Tag", placeholder: "e.g. feature", value: "fi", show_clear: true,
                         show_trigger: true, auto_highlight: true, items: %w[feature fix bug docs], class: "max-w-xs")
      end

      def groups
        render_component(name: "fruit", label: "Fruit", placeholder: "e.g. apple", class: "max-w-xs",
                         items: [ { group: "Fruits", items: %w[Apple Banana] },
                                  { group: "Vegetables", items: %w[Carrot Leek] } ])
      end

      def small_and_disabled
        render_component(name: "tag", label: "Tag", placeholder: "Search items", size: :sm, disabled: true,
                         items: %w[feature fix], class: "max-w-xs")
      end

      def status_line
        render_component(name: "fruit", label: "Fruit", placeholder: "e.g. apple", class: "max-w-xs",
                         status: { found: { one: "%{count} fruit", other: "%{count} fruits" } },
                         items: %w[Apple Apricot Banana])
      end
    end
  end
end
