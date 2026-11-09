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
    end
  end
end
