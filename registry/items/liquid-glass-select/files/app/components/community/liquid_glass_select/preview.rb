# frozen_string_literal: true

module Community
  module LiquidGlassSelect
    class Preview < Poetry::Core::Preview::Base
      SPEEDS = [
        { value: "standard", label: "Standard" },
        { value: "express", label: "Express" },
        { value: "same-day", label: "Same day" },
        { value: "pickup", label: "Pickup (closed today)", disabled: true }
      ].freeze

      def default
        render_component(label: "Delivery", placeholder: "Choose a speed", name: "delivery", options: SPEEDS)
      end

      def chosen_quick
        render_component(label: "Delivery", value: "express", tempo: :quick, options: SPEEDS)
      end

      def disabled
        render_component(label: "Delivery", placeholder: "Choose a speed", disabled: true, options: SPEEDS)
      end
    end
  end
end
