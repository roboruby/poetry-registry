# frozen_string_literal: true

module Community
  module ReactAriaTailwindMeter
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(value: 50, label: "Storage space")
      def warning = render_component(value: 75, label: "Storage space")
      def full = render_component(value: 90, label: "Storage space")
      def with_value_text = render_component(value: 46, max: 50, label: "Disk", value_text: "46 of 50 GB")
    end
  end
end
