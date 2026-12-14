# frozen_string_literal: true

module Community
  module ReuiColorPicker
    class Preview < Poetry::Core::Preview::Base
      PRESETS = %w[#ef4444 #f97316 #eab308 #22c55e #06b6d4 #3b82f6 #8b5cf6 #ec4899].freeze

      def default
        render_component(value: "#0ea5e9", label: "Accent color")
      end

      def inline
        render_component(value: "#6366f1", alpha: true, swatches: PRESETS, label: "Fill color", class: "max-w-80") do |picker|
          picker.panel
        end
      end

      def input
        render_component(value: "#f8fafc", label: "Canvas background", class: "max-w-xs") do |picker|
          safe_join([ picker.input, picker.popover ])
        end
      end
    end
  end
end
