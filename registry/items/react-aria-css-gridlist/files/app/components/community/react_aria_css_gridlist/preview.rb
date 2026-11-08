# frozen_string_literal: true

module Community
  module ReactAriaCssGridlist
    class Preview < Poetry::Core::Preview::Base
      PHOTOS = [
        { value: "1", title: "Mountain lake", description: "Pietro De Grandi",
          src: "https://images.unsplash.com/photo-1506744038136-46273834b3fb?w=400&q=80" },
        { value: "2", title: "Misty valley", description: "Kalen Emsley",
          src: "https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?w=400&q=80" },
        { value: "3", title: "Concert lights", description: "Vishnu R Nair",
          src: "https://images.unsplash.com/photo-1470225620780-dba8ba36b745?w=400&q=80" }
      ].freeze

      def default = render_component(label: "Photos", selection_mode: :multiple, selected: [ "2" ], items: PHOTOS)
      def single = render_component(label: "Photos", selection_mode: :single, selected: [ "1" ], items: PHOTOS)
      def stack = render_component(label: "Photos", layout: :stack, items: PHOTOS)
    end
  end
end
