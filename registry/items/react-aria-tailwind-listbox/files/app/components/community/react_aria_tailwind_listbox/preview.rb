# frozen_string_literal: true

module Community
  module ReactAriaTailwindListbox
    class Preview < Poetry::Core::Preview::Base
      ANIMALS = [
        { value: "aardvark", label: "Aardvark" },
        { value: "cat", label: "Cat" },
        { value: "dog", label: "Dog" },
        { value: "kangaroo", label: "Kangaroo" },
        { value: "panda", label: "Panda", disabled: true },
        { value: "snake", label: "Snake" }
      ].freeze

      def default
        render_component(label: "Favorite animals", selection_mode: :multiple, selected: %w[cat dog kangaroo], items: ANIMALS)
      end

      def dropdown
        render_component(label: "Favorite animal", selection_mode: :single, selected: [ "dog" ], items: ANIMALS, variant: :dropdown)
      end
    end
  end
end
