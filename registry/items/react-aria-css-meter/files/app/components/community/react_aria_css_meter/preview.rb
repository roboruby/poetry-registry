# frozen_string_literal: true

module Community
  module ReactAriaCssMeter
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(value: 25, label: "Storage space")
      def warning = render_component(value: 80, label: "Storage space")
      def full = render_component(value: 95, label: "Storage space")
      def with_value_text = render_component(value: 46, max: 50, label: "Disk", value_text: "46 of 50 GB")
    end
  end
end
