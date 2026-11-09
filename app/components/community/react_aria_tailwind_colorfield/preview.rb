# frozen_string_literal: true

module Community
  module ReactAriaTailwindColorfield
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(label: "Color", name: "color", value: "#7f007f")
      def with_description = render_component(label: "Background", value: "#fff",
                                               description: "Hex, with or without the #.")
      def empty = render_component(label: "Accent", placeholder: "#000000")
      def with_error = render_component(label: "Border", value: "#e11d48", error: "Pick a darker colour.")
      def disabled = render_component(label: "Locked", value: "#0ea5e9", disabled: true)
    end
  end
end
