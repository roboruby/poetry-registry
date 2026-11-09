# frozen_string_literal: true

module Community
  module ReactAriaTailwindCombobox
    class Preview < Poetry::Core::Preview::Base
      ANIMALS = [
        { value: "aardvark", label: "Aardvark" },
        { value: "cat", label: "Cat" },
        { value: "dog", label: "Dog" },
        { value: "kangaroo", label: "Kangaroo" },
        { value: "panda", label: "Panda" },
        { value: "snake", label: "Snake" }
      ].freeze

      def default
        render_component(label: "Favorite animal", placeholder: "Select an animal", items: ANIMALS)
      end

      def multiple
        render_component(label: "Animals", selection_mode: :multiple, selected: %w[cat dog], items: ANIMALS)
      end
    end
  end
end
