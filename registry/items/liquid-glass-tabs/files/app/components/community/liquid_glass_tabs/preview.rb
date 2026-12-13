# frozen_string_literal: true

module Community
  module LiquidGlassTabs
    class Preview < Poetry::Core::Preview::Base
      RANGES = [
        { value: "day", label: "Day" }, { value: "week", label: "Week" },
        { value: "month", label: "Month" }, { value: "year", label: "Year" }
      ].freeze

      def default = render_component(label: "Range", value: "week", options: RANGES)
      def large = render_component(label: "Range", value: "week", size: :lg, options: RANGES)
      def small = render_component(label: "Range", value: "day", size: :sm, name: "range", options: RANGES)

      def vertical
        render_component(label: "Tools", value: "select", orientation: :vertical, size: :lg, options: [
                           { value: "select", label: "Select", icon: :"mouse-pointer-2" },
                           { value: "crop", label: "Crop", icon: :crop },
                           { value: "text", label: "Type", icon: :type }
                         ])
      end

      def none_selected = render_component(label: "Range", options: RANGES)
    end
  end
end
