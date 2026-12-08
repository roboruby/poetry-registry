# frozen_string_literal: true

module Community
  module ReactAriaTailwindGridlist
    class Preview < Poetry::Core::Preview::Base
      FLAVORS = [
        { value: "chocolate", label: "Chocolate" },
        { value: "mint", label: "Mint" },
        { value: "strawberry", label: "Strawberry" },
        { value: "vanilla", label: "Vanilla", disabled: true }
      ].freeze

      def default = render_component(label: "Ice cream flavors", selection_mode: :multiple, selected: [ "mint" ], items: FLAVORS)
      def single = render_component(label: "Ice cream flavor", selection_mode: :single, selected: [ "chocolate" ], items: FLAVORS)
      def horizontal = render_component(label: "Ice cream flavors", orientation: "horizontal", selection_mode: :multiple, items: FLAVORS)

      # Rows that act on a click or Enter while nothing is selected, each with
      # a second line as its content.
      def actions
        rows = FLAVORS.map do |flavor|
          lines = tag.span(class: "flex flex-col") { safe_join([ tag.span(flavor[:label]), tag.span("Ice cream", class: "text-xs text-muted-foreground") ]) }
          flavor.merge(content: lines)
        end
        render_component(label: "Ice cream flavors", selection_mode: :multiple, actions: true, items: rows)
      end
    end
  end
end
