# frozen_string_literal: true

module Community
  module CultUiHaloSegmented
    class Preview < Poetry::Core::Preview::Base
      RANGES = [
        { value: "day", label: "Day" },
        { value: "week", label: "Week" },
        { value: "month", label: "Month" }
      ].freeze

      VIEWS = [
        { value: "list", label: "List" },
        { value: "board", label: "Board" },
        { value: "timeline", label: "Timeline", disabled: true }
      ].freeze

      def default = render_component(items: RANGES, value: "week", label: "Time range")
      def first_by_default = render_component(items: RANGES, label: "Time range")
      def solid = render_component(items: RANGES, value: "month", label: "Time range", translucent: false)
      def disabled_item = render_component(items: VIEWS, value: "board", label: "View")
      def disabled = render_component(items: RANGES, value: "day", label: "Time range", disabled: true)
    end
  end
end
